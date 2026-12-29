import 'package:cloud_firestore/cloud_firestore.dart';

/// Salon-wide configuration managed manually by the Owner (`settings/salon`).
class SalonSettings {
  final String salonName;
  final String tagline;
  final String description;
  final String phone;
  final String email;
  final String address;
  final String openingTime;
  final String closingTime;
  final List<String> workingDays;
  final List<String> holidays; // ISO YYYY-MM-DD strings
  final List<String> paymentMethods;
  final bool acceptCash;
  final bool onlineBookingEnabled;
  final bool autoConfirmAppointments;
  final bool pushNotificationsEnabled;
  final int cancellationWindowHours;
  final int advanceBookingDays;
  final String bookingPolicyNotes;
  final bool configuredInfo;
  final bool configuredContact;
  final bool configuredHours;
  final bool configuredWorkingDays;
  final bool configuredPayments;
  final bool configuredPolicies;
  final bool setupCompleted;

  const SalonSettings({
    this.salonName = 'HEER Beauty Saloon',
    this.tagline = 'Your Beauty, Our Passion',
    this.description = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.openingTime = '10:00 AM',
    this.closingTime = '08:00 PM',
    this.workingDays = const [],
    this.holidays = const [],
    this.paymentMethods = const [],
    this.acceptCash = true,
    this.onlineBookingEnabled = true,
    this.autoConfirmAppointments = false,
    this.pushNotificationsEnabled = true,
    this.cancellationWindowHours = 12,
    this.advanceBookingDays = 60,
    this.bookingPolicyNotes = '',
    this.configuredInfo = false,
    this.configuredContact = false,
    this.configuredHours = false,
    this.configuredWorkingDays = false,
    this.configuredPayments = false,
    this.configuredPolicies = false,
    this.setupCompleted = false,
  });

  static const List<String> allWeekDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> supportedPaymentMethods = [
    'Cash at Salon',
    'JazzCash',
    'Easypaisa',
    'Debit/Credit Card',
    'Bank Transfer',
  ];

  SalonSettings copyWith({
    String? salonName,
    String? tagline,
    String? description,
    String? phone,
    String? email,
    String? address,
    String? openingTime,
    String? closingTime,
    List<String>? workingDays,
    List<String>? holidays,
    List<String>? paymentMethods,
    bool? acceptCash,
    bool? onlineBookingEnabled,
    bool? autoConfirmAppointments,
    bool? pushNotificationsEnabled,
    int? cancellationWindowHours,
    int? advanceBookingDays,
    String? bookingPolicyNotes,
    bool? configuredInfo,
    bool? configuredContact,
    bool? configuredHours,
    bool? configuredWorkingDays,
    bool? configuredPayments,
    bool? configuredPolicies,
    bool? setupCompleted,
  }) {
    return SalonSettings(
      salonName: salonName ?? this.salonName,
      tagline: tagline ?? this.tagline,
      description: description ?? this.description,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      openingTime: openingTime ?? this.openingTime,
      closingTime: closingTime ?? this.closingTime,
      workingDays: workingDays ?? this.workingDays,
      holidays: holidays ?? this.holidays,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      acceptCash: acceptCash ?? this.acceptCash,
      onlineBookingEnabled: onlineBookingEnabled ?? this.onlineBookingEnabled,
      autoConfirmAppointments:
          autoConfirmAppointments ?? this.autoConfirmAppointments,
      pushNotificationsEnabled:
          pushNotificationsEnabled ?? this.pushNotificationsEnabled,
      cancellationWindowHours:
          cancellationWindowHours ?? this.cancellationWindowHours,
      advanceBookingDays: advanceBookingDays ?? this.advanceBookingDays,
      bookingPolicyNotes: bookingPolicyNotes ?? this.bookingPolicyNotes,
      configuredInfo: configuredInfo ?? this.configuredInfo,
      configuredContact: configuredContact ?? this.configuredContact,
      configuredHours: configuredHours ?? this.configuredHours,
      configuredWorkingDays:
          configuredWorkingDays ?? this.configuredWorkingDays,
      configuredPayments: configuredPayments ?? this.configuredPayments,
      configuredPolicies: configuredPolicies ?? this.configuredPolicies,
      setupCompleted: setupCompleted ?? this.setupCompleted,
    );
  }

  static bool isCashMethod(String method) {
    final lower = method.trim().toLowerCase();
    return lower == 'cash' || lower.startsWith('cash ');
  }

  /// Active payment methods filtered by [acceptCash].
  List<String> get effectivePaymentMethods {
    if (paymentMethods.isEmpty) return const [];
    if (acceptCash) return paymentMethods;
    return paymentMethods.where((m) => !isCashMethod(m)).toList();
  }

  /// Returns true if [date] falls on an active working day and not a holiday.
  bool isOpenOn(DateTime date) {
    final iso =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    if (holidays.contains(iso)) return false;
    if (workingDays.isEmpty) return true;
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dayLabel = names[date.weekday - 1];
    return workingDays.contains(dayLabel);
  }

  Map<String, dynamic> toMap() {
    return {
      'salonName': salonName.trim(),
      'tagline': tagline.trim(),
      'description': description.trim(),
      'phone': phone.trim(),
      'email': email.trim(),
      'address': address.trim(),
      'openingTime': openingTime.trim(),
      'closingTime': closingTime.trim(),
      'workingDays': workingDays,
      'holidays': holidays,
      'paymentMethods': paymentMethods,
      'acceptCash': acceptCash,
      'onlineBookingEnabled': onlineBookingEnabled,
      'autoConfirmAppointments': autoConfirmAppointments,
      'pushNotificationsEnabled': pushNotificationsEnabled,
      'cancellationWindowHours': cancellationWindowHours,
      'advanceBookingDays': advanceBookingDays,
      'bookingPolicyNotes': bookingPolicyNotes.trim(),
      'configuredInfo': configuredInfo,
      'configuredContact': configuredContact,
      'configuredHours': configuredHours,
      'configuredWorkingDays': configuredWorkingDays,
      'configuredPayments': configuredPayments,
      'configuredPolicies': configuredPolicies,
      'setupCompleted': setupCompleted,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory SalonSettings.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const SalonSettings();
    return SalonSettings(
      salonName: (map['salonName'] as String?)?.isNotEmpty == true
          ? map['salonName'] as String
          : 'HEER Beauty Saloon',
      tagline: map['tagline'] as String? ?? 'Your Beauty, Our Passion',
      description: map['description'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      email: map['email'] as String? ?? '',
      address: map['address'] as String? ?? '',
      openingTime: map['openingTime'] as String? ?? '10:00 AM',
      closingTime: map['closingTime'] as String? ?? '08:00 PM',
      workingDays: List<String>.from(map['workingDays'] ?? const []),
      holidays: List<String>.from(map['holidays'] ?? const []),
      paymentMethods: List<String>.from(map['paymentMethods'] ?? const []),
      acceptCash: map['acceptCash'] as bool? ?? true,
      onlineBookingEnabled: map['onlineBookingEnabled'] as bool? ?? true,
      autoConfirmAppointments: map['autoConfirmAppointments'] as bool? ?? false,
      pushNotificationsEnabled:
          map['pushNotificationsEnabled'] as bool? ?? true,
      cancellationWindowHours:
          (map['cancellationWindowHours'] as num?)?.toInt() ?? 12,
      advanceBookingDays: (map['advanceBookingDays'] as num?)?.toInt() ?? 60,
      bookingPolicyNotes: map['bookingPolicyNotes'] as String? ?? '',
      configuredInfo: map['configuredInfo'] as bool? ?? false,
      configuredContact: map['configuredContact'] as bool? ?? false,
      configuredHours: map['configuredHours'] as bool? ?? false,
      configuredWorkingDays: map['configuredWorkingDays'] as bool? ?? false,
      configuredPayments: map['configuredPayments'] as bool? ?? false,
      configuredPolicies: map['configuredPolicies'] as bool? ?? false,
      setupCompleted: map['setupCompleted'] as bool? ?? false,
    );
  }
}

/// Role permissions configured by the Owner (`settings/permissions`).
/// Owner always retains full access. No Receptionist role exists.
class RolePermissionsConfig {
  // Admin / Manager permissions
  final bool adminManageAppointments;
  final bool adminManageCustomers;
  final bool adminManageStaff;
  final bool adminManageServices;
  final bool adminManagePackages;
  final bool adminManagePayments;
  final bool adminManageRefunds;
  final bool adminViewReports;
  final bool adminManageGallery;
  final bool adminManageOffers;
  final bool adminSendNotifications;
  final bool adminManageSettings;

  // Staff / Beautician permissions
  final bool staffUpdateAppointmentStatus;
  final bool staffManageOwnAvailability;
  final bool staffViewCustomerPhone;

  const RolePermissionsConfig({
    this.adminManageAppointments = true,
    this.adminManageCustomers = true,
    this.adminManageStaff = true,
    this.adminManageServices = true,
    this.adminManagePackages = true,
    this.adminManagePayments = true,
    this.adminManageRefunds = true,
    this.adminViewReports = true,
    this.adminManageGallery = true,
    this.adminManageOffers = true,
    this.adminSendNotifications = true,
    this.adminManageSettings = false,
    this.staffUpdateAppointmentStatus = true,
    this.staffManageOwnAvailability = true,
    this.staffViewCustomerPhone = false,
  });

  RolePermissionsConfig copyWith({
    bool? adminManageAppointments,
    bool? adminManageCustomers,
    bool? adminManageStaff,
    bool? adminManageServices,
    bool? adminManagePackages,
    bool? adminManagePayments,
    bool? adminManageRefunds,
    bool? adminViewReports,
    bool? adminManageGallery,
    bool? adminManageOffers,
    bool? adminSendNotifications,
    bool? adminManageSettings,
    bool? staffUpdateAppointmentStatus,
    bool? staffManageOwnAvailability,
    bool? staffViewCustomerPhone,
  }) {
    return RolePermissionsConfig(
      adminManageAppointments:
          adminManageAppointments ?? this.adminManageAppointments,
      adminManageCustomers: adminManageCustomers ?? this.adminManageCustomers,
      adminManageStaff: adminManageStaff ?? this.adminManageStaff,
      adminManageServices: adminManageServices ?? this.adminManageServices,
      adminManagePackages: adminManagePackages ?? this.adminManagePackages,
      adminManagePayments: adminManagePayments ?? this.adminManagePayments,
      adminManageRefunds: adminManageRefunds ?? this.adminManageRefunds,
      adminViewReports: adminViewReports ?? this.adminViewReports,
      adminManageGallery: adminManageGallery ?? this.adminManageGallery,
      adminManageOffers: adminManageOffers ?? this.adminManageOffers,
      adminSendNotifications:
          adminSendNotifications ?? this.adminSendNotifications,
      adminManageSettings: adminManageSettings ?? this.adminManageSettings,
      staffUpdateAppointmentStatus:
          staffUpdateAppointmentStatus ?? this.staffUpdateAppointmentStatus,
      staffManageOwnAvailability:
          staffManageOwnAvailability ?? this.staffManageOwnAvailability,
      staffViewCustomerPhone:
          staffViewCustomerPhone ?? this.staffViewCustomerPhone,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'adminManageAppointments': adminManageAppointments,
      'adminManageCustomers': adminManageCustomers,
      'adminManageStaff': adminManageStaff,
      'adminManageServices': adminManageServices,
      'adminManagePackages': adminManagePackages,
      'adminManagePayments': adminManagePayments,
      'adminManageRefunds': adminManageRefunds,
      'adminViewReports': adminViewReports,
      'adminManageGallery': adminManageGallery,
      'adminManageOffers': adminManageOffers,
      'adminSendNotifications': adminSendNotifications,
      'adminManageSettings': adminManageSettings,
      'staffUpdateAppointmentStatus': staffUpdateAppointmentStatus,
      'staffManageOwnAvailability': staffManageOwnAvailability,
      'staffViewCustomerPhone': staffViewCustomerPhone,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory RolePermissionsConfig.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const RolePermissionsConfig();
    return RolePermissionsConfig(
      adminManageAppointments: map['adminManageAppointments'] as bool? ?? true,
      adminManageCustomers: map['adminManageCustomers'] as bool? ?? true,
      adminManageStaff: map['adminManageStaff'] as bool? ?? true,
      adminManageServices: map['adminManageServices'] as bool? ?? true,
      adminManagePackages: map['adminManagePackages'] as bool? ?? true,
      adminManagePayments: map['adminManagePayments'] as bool? ?? true,
      adminManageRefunds: map['adminManageRefunds'] as bool? ?? true,
      adminViewReports: map['adminViewReports'] as bool? ?? true,
      adminManageGallery: map['adminManageGallery'] as bool? ?? true,
      adminManageOffers: map['adminManageOffers'] as bool? ?? true,
      adminSendNotifications: map['adminSendNotifications'] as bool? ?? true,
      adminManageSettings: map['adminManageSettings'] as bool? ?? false,
      staffUpdateAppointmentStatus:
          map['staffUpdateAppointmentStatus'] as bool? ?? true,
      staffManageOwnAvailability:
          map['staffManageOwnAvailability'] as bool? ?? true,
      staffViewCustomerPhone: map['staffViewCustomerPhone'] as bool? ?? false,
    );
  }
}
