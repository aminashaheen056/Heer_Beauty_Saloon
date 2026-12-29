import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:heer_beauty_saloon/models/appointment_model.dart';
import 'package:heer_beauty_saloon/models/payment_models.dart';
import 'package:heer_beauty_saloon/models/salon_settings_model.dart';
import 'package:heer_beauty_saloon/models/service_models.dart';
import 'package:heer_beauty_saloon/models/staff_model.dart';
import 'package:heer_beauty_saloon/utils/formatters.dart';
import 'package:heer_beauty_saloon/utils/validators.dart';

void main() {
  group('ApprovedServiceCatalog rules', () {
    test('contains required main categories and Hair Services hierarchy', () {
      final categoryNames =
          ApprovedServiceCatalog.categories.map((c) => c.name).toList();
      expect(
        categoryNames,
        equals([
          'Hair Services',
          'Makeup Services',
          'Skin Care',
          'Hands & Feet Care',
          'Waxing',
          'Threading & Eyebrow Services',
          'Mehndi',
        ]),
      );

      final hair = ApprovedServiceCatalog.categories.firstWhere(
        (c) => c.name == 'Hair Services',
      );
      expect(
        hair.subcategories.map((s) => s.name).toList(),
        equals([
          'Hair Cutting',
          'Hair Styling',
          'Hair Coloring',
          'Hair Treatments',
        ]),
      );
    });

    test('strictly excludes prohibited service options', () {
      final allServices = ApprovedServiceCatalog.categories
          .expand((c) => c.subcategories)
          .expand((s) => s.services)
          .map((s) => s.name.toLowerCase())
          .toSet();

      const excluded = [
        'highlights',
        'balayage',
        'hair wash',
        'dandruff treatment',
        'hair smoothening',
        'hd makeup',
        'soft glam makeup',
        'eyebrow cleanup',
        'full leg wax',
        'full arm wax',
        'underarm wax',
        'bikini wax',
        'full body wax',
      ];

      for (final item in excluded) {
        expect(
          allServices.contains(item),
          isFalse,
          reason: 'Excluded item "$item" must not exist in ApprovedServiceCatalog',
        );
      }
    });
  });

  group('SalonSettings behavior', () {
    test('respects workingDays and holidays in isOpenOn', () {
      const settings = SalonSettings(
        workingDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
        holidays: ['2026-08-14'],
      );

      // 2026-08-10 is Monday (open)
      expect(settings.isOpenOn(DateTime(2026, 8, 10)), isTrue);
      // 2026-08-09 is Sunday (closed)
      expect(settings.isOpenOn(DateTime(2026, 8, 9)), isFalse);
      // 2026-08-14 is Friday holiday (closed)
      expect(settings.isOpenOn(DateTime(2026, 8, 14)), isFalse);
    });

    test('effectivePaymentMethods filters cash when acceptCash is false', () {
      const cashEnabled = SalonSettings(
        paymentMethods: ['Cash at Salon', 'JazzCash', 'Easypaisa'],
        acceptCash: true,
      );
      expect(
        cashEnabled.effectivePaymentMethods,
        equals(['Cash at Salon', 'JazzCash', 'Easypaisa']),
      );

      final cashDisabled = cashEnabled.copyWith(acceptCash: false);
      expect(
        cashDisabled.effectivePaymentMethods,
        equals(['JazzCash', 'Easypaisa']),
      );
      expect(SalonSettings.isCashMethod('Cash at Salon'), isTrue);
      expect(SalonSettings.isCashMethod('JazzCash'), isFalse);
    });
  });

  group('StaffMemberModel eligibility & schedule', () {
    test('checks category/service eligibility and working days', () {
      const beautician = StaffMemberModel(
        id: 'staff-1',
        name: 'Beautician A',
        role: 'staff',
        workingDays: ['Tue', 'Wed', 'Thu'],
        eligibleCategoryIds: ['cat-hair'],
        eligibleServiceIds: ['svc-bob'],
      );

      expect(beautician.canPerformService(serviceId: 'svc-bob'), isTrue);
      expect(beautician.canPerformService(categoryId: 'cat-hair'), isTrue);
      expect(
        beautician.canPerformService(serviceId: 'svc-mehndi', categoryId: 'cat-mehndi'),
        isFalse,
      );

      // 2026-08-11 is Tuesday; 2026-08-10 is Monday
      expect(beautician.worksOnDate(DateTime(2026, 8, 11)), isTrue);
      expect(beautician.worksOnDate(DateTime(2026, 8, 10)), isFalse);
    });

    test('allows any service when no restrictions are configured', () {
      const unrestricted = StaffMemberModel(id: 'staff-2', name: 'Beautician B');
      expect(
        unrestricted.canPerformService(serviceId: 'any', categoryId: 'any'),
        isTrue,
      );
    });
  });

  group('PaymentTransactionModel revenue calculations', () {
    final now = DateTime(2026, 8, 12);

    test('counts Paid and Partially Paid collected amounts only', () {
      final paid = PaymentTransactionModel(
        id: 'tx-1',
        receiptNumber: 'RCP-1',
        userId: 'u1',
        customerName: 'Customer 1',
        serviceName: 'Bob Cut',
        method: 'Cash at Salon',
        amount: 3000,
        status: PaymentStatus.paid,
        date: now,
      );
      expect(paid.collectedAmount, equals(3000));
      expect(paid.outstandingAmount, equals(0));

      final partial = PaymentTransactionModel(
        id: 'tx-2',
        receiptNumber: 'RCP-2',
        userId: 'u1',
        customerName: 'Customer 1',
        serviceName: 'Bridal Makeup',
        method: 'JazzCash',
        amount: 25000,
        paidAmount: 10000,
        status: PaymentStatus.partiallyPaid,
        date: now,
      );
      expect(partial.collectedAmount, equals(10000));
      expect(partial.outstandingAmount, equals(15000));

      final pending = PaymentTransactionModel(
        id: 'tx-3',
        receiptNumber: 'RCP-3',
        userId: 'u1',
        customerName: 'Customer 1',
        serviceName: 'Facial',
        method: 'Cash at Salon',
        amount: 4500,
        status: PaymentStatus.pending,
        date: now,
      );
      expect(pending.collectedAmount, equals(0));
      expect(pending.outstandingAmount, equals(4500));

      final refunded = PaymentTransactionModel(
        id: 'tx-4',
        receiptNumber: 'RCP-4',
        userId: 'u1',
        customerName: 'Customer 1',
        serviceName: 'Facial',
        method: 'Cash at Salon',
        amount: 4500,
        paidAmount: 4500,
        status: PaymentStatus.refunded,
        date: now,
      );
      expect(refunded.collectedAmount, equals(0));
      expect(refunded.outstandingAmount, equals(0));
    });
  });

  group('HeerFormatters & Validators', () {
    test('formats prices, dates, durations, and detects overlapping intervals', () {
      expect(HeerFormatters.formatPrice(12500), equals('Rs. 12,500'));
      expect(HeerFormatters.parsePrice('Rs. 12,500'), equals(12500));
      expect(HeerFormatters.durationText(90), equals('90 min'));
      expect(HeerFormatters.durationText(120), equals('2 hours'));
      expect(
        HeerFormatters.formatTime(const TimeOfDay(hour: 14, minute: 30)),
        equals('2:30 PM'),
      );
      expect(
        HeerFormatters.parseTime('2:30 PM'),
        equals(const TimeOfDay(hour: 14, minute: 30)),
      );

      // 10:00 (600) for 60 min overlaps with 10:30 (630) for 30 min
      expect(
        HeerFormatters.intervalsOverlap(
          startA: 600,
          durationA: 60,
          startB: 630,
          durationB: 30,
        ),
        isTrue,
      );

      // 10:00 (600) for 60 min does NOT overlap with 11:00 (660) for 30 min
      expect(
        HeerFormatters.intervalsOverlap(
          startA: 600,
          durationA: 60,
          startB: 660,
          durationB: 30,
        ),
        isFalse,
      );
    });

    test('validates emails and passwords accurately', () {
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email('invalid-email'), isNotNull);
      expect(Validators.newPassword('12345'), isNotNull);
      expect(Validators.newPassword('123456'), isNull);
      expect(Validators.confirmPassword('123456', '123456'), isNull);
      expect(Validators.confirmPassword('123456', '654321'), isNotNull);
    });
  });
}
