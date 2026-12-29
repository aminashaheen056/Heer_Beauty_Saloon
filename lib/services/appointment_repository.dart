import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/appointment_model.dart';
import '../models/staff_model.dart';
import '../utils/formatters.dart';
import 'audit_log_repository.dart';
import 'notification_repository.dart';
import 'salon_settings_repository.dart';

/// Generic result wrapper for Firestore repository operations.
class RepositoryResult<T> {
  final bool success;
  final T? data;
  final String? errorMessage;

  const RepositoryResult.ok([this.data])
      : success = true,
        errorMessage = null;

  const RepositoryResult.failure(this.errorMessage)
      : success = false,
        data = null;
}

/// Handles all Cloud Firestore CRUD operations for appointments,
/// including double-booking, staff conflict prevention, and transaction sync.
class AppointmentRepository {
  AppointmentRepository._();

  static final AppointmentRepository instance = AppointmentRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _appointmentsRef =>
      _firestore.collection('appointments');

  CollectionReference<Map<String, dynamic>> get _txRef =>
      _firestore.collection('transactions');

  CollectionReference<Map<String, dynamic>> get _staffRef =>
      _firestore.collection('staff');

  CollectionReference<Map<String, dynamic>> get _busySlotsRef =>
      _firestore.collection('busySlots');

  Future<void> _syncBusySlot({
    required String appointmentId,
    required String staffId,
    required String dateKey,
    required String appointmentTime,
    required int durationMinutes,
    required String status,
    String userId = '',
  }) async {
    if (appointmentId.isEmpty) return;
    if (staffId.isEmpty || status == AppointmentStatus.cancelled) {
      await _busySlotsRef.doc(appointmentId).delete();
      return;
    }
    await _busySlotsRef.doc(appointmentId).set({
      'appointmentId': appointmentId,
      'userId': userId,
      'staffId': staffId,
      'dateKey': dateKey,
      'appointmentTime': appointmentTime,
      'durationMinutes': durationMinutes,
      'active': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Real-time stream of appointments owned by [userId], newest first.
  Stream<List<AppointmentModel>> streamCustomerAppointments(String userId) {
    if (userId.isEmpty) return Stream.value([]);
    return _appointmentsRef
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map(AppointmentModel.fromDocument).toList();
      list.sort((a, b) {
        final aTime = a.createdAt ?? a.appointmentDate;
        final bTime = b.createdAt ?? b.appointmentDate;
        return bTime.compareTo(aTime);
      });
      return list;
    });
  }

  /// Real-time stream of all appointments for Owner / Admin / Manager.
  Stream<List<AppointmentModel>> streamAllAppointments() {
    return _appointmentsRef.snapshots().map((snapshot) {
      final list = snapshot.docs.map(AppointmentModel.fromDocument).toList();
      list.sort((a, b) {
        final aTime = a.createdAt ?? a.appointmentDate;
        final bTime = b.createdAt ?? b.appointmentDate;
        return bTime.compareTo(aTime);
      });
      return list;
    });
  }

  /// Real-time stream of appointments assigned to a Staff/Beautician.
  Stream<List<AppointmentModel>> streamStaffAppointments({
    required String staffUid,
    String? staffDocId,
  }) {
    if (staffUid.isEmpty && (staffDocId == null || staffDocId.isEmpty)) {
      return Stream.value([]);
    }
    return _appointmentsRef
        .where('staffUid', isEqualTo: staffUid)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map(AppointmentModel.fromDocument).toList();
      list.sort((a, b) {
        final d = a.appointmentDate.compareTo(b.appointmentDate);
        if (d != 0) return d;
        return HeerFormatters.minutesFromString(a.appointmentTime)
            .compareTo(HeerFormatters.minutesFromString(b.appointmentTime));
      });
      return list;
    });
  }

  /// Validates salon open days, holidays, and opening/closing hours.
  Future<String?> _validateSalonSchedule(AppointmentModel appointment) async {
    final settings = await SalonSettingsRepository.instance.getSettings();
    if (!settings.isOpenOn(appointment.appointmentDate)) {
      return 'The salon is closed on the selected date.';
    }
    if (settings.configuredHours) {
      final openMin = HeerFormatters.minutesFromString(settings.openingTime);
      final closeMin = HeerFormatters.minutesFromString(settings.closingTime);
      final startMin =
          HeerFormatters.minutesFromString(appointment.appointmentTime);
      final endMin = startMin + appointment.durationMinutes;
      if (startMin < openMin || endMin > closeMin) {
        return 'Selected time is outside salon hours (${settings.openingTime} - ${settings.closingTime}).';
      }
    }
    return null;
  }

  /// Checks whether customer already has a non-cancelled overlapping booking.
  Future<bool> _hasCustomerConflict({
    required String userId,
    required String dateKey,
    required String appointmentTime,
    required int durationMinutes,
    String? excludeId,
  }) async {
    if (userId.isEmpty) return false;
    final query = await _appointmentsRef
        .where('userId', isEqualTo: userId)
        .where('dateKey', isEqualTo: dateKey)
        .get();

    final startA = HeerFormatters.minutesFromString(appointmentTime);
    for (final doc in query.docs) {
      if (excludeId != null && doc.id == excludeId) continue;
      final data = doc.data();
      final status = data['appointmentStatus'] as String? ?? '';
      if (status == AppointmentStatus.cancelled) continue;
      final startB = HeerFormatters.minutesFromString(
        data['appointmentTime'] as String? ?? '',
      );
      final durB = (data['durationMinutes'] as num?)?.toInt() ?? 45;
      if (HeerFormatters.intervalsOverlap(
        startA: startA,
        durationA: durationMinutes,
        startB: startB,
        durationB: durB,
      )) {
        return true;
      }
    }
    return false;
  }

  /// Checks whether the selected staff member is active, on duty, works that day/shift,
  /// and has no overlapping non-cancelled appointment.
  Future<String?> validateStaffAvailability({
    required String staffId,
    required DateTime date,
    required String dateKey,
    required String appointmentTime,
    required int durationMinutes,
    String? excludeAppointmentId,
  }) async {
    if (staffId.isEmpty) return null;

    final staffDoc = await _staffRef.doc(staffId).get();
    if (!staffDoc.exists) {
      return 'Selected beautician was not found.';
    }
    final staff = StaffMemberModel.fromDocument(staffDoc);
    if (!staff.active || !staff.onDuty) {
      return '${staff.name} is currently unavailable for bookings.';
    }
    if (!staff.worksOnDate(date)) {
      return '${staff.name} does not work on that day.';
    }

    final startA = HeerFormatters.minutesFromString(appointmentTime);
    final endA = startA + (durationMinutes <= 0 ? 30 : durationMinutes);
    final shiftStart = HeerFormatters.minutesFromString(staff.startTime);
    final shiftEnd = HeerFormatters.minutesFromString(staff.endTime);
    if (startA < shiftStart || endA > shiftEnd) {
      return '${staff.name} is only available from ${staff.startTime} to ${staff.endTime}.';
    }

    final existing = await _busySlotsRef
        .where('staffId', isEqualTo: staffId)
        .where('dateKey', isEqualTo: dateKey)
        .get();
    for (final doc in existing.docs) {
      if (excludeAppointmentId != null && doc.id == excludeAppointmentId) {
        continue;
      }
      final data = doc.data();
      if (data['active'] == false) continue;
      final startB = HeerFormatters.minutesFromString(
        data['appointmentTime'] as String? ?? '',
      );
      final durB = (data['durationMinutes'] as num?)?.toInt() ?? 45;
      if (HeerFormatters.intervalsOverlap(
        startA: startA,
        durationA: durationMinutes,
        startB: startB,
        durationB: durB,
      )) {
        return '${staff.name} already has a booking around $appointmentTime. Please choose another slot or beautician.';
      }
    }
    return null;
  }

  /// Creates a new appointment document in Firestore with schedule, conflict & transaction sync.
  Future<RepositoryResult<AppointmentModel>> createAppointment(
    AppointmentModel appointment, {
    bool isAdminWalkIn = false,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return const RepositoryResult.failure(
          'You must be logged in to book an appointment.',
        );
      }

      if (!isAdminWalkIn) {
        final userDoc =
            await _firestore.collection('users').doc(user.uid).get();
        if (userDoc.data()?['blocked'] == true) {
          return const RepositoryResult.failure(
            'Your account is currently blocked from booking.',
          );
        }
      }

      final settings = await SalonSettingsRepository.instance.getSettings();
      if (!isAdminWalkIn && !settings.onlineBookingEnabled) {
        return const RepositoryResult.failure(
          'Online booking is currently paused by the salon.',
        );
      }

      final scheduleErr = await _validateSalonSchedule(appointment);
      if (scheduleErr != null) {
        return RepositoryResult.failure(scheduleErr);
      }

      final ownedAppointment = appointment.copyWith(
        userId: isAdminWalkIn ? appointment.userId : user.uid,
        customerEmail: appointment.customerEmail.isNotEmpty
            ? appointment.customerEmail
            : (isAdminWalkIn ? '' : (user.email ?? '')),
        appointmentStatus: !isAdminWalkIn &&
                settings.autoConfirmAppointments &&
                appointment.appointmentStatus == AppointmentStatus.pending
            ? AppointmentStatus.upcoming
            : appointment.appointmentStatus,
        isConfirmed: !isAdminWalkIn && settings.autoConfirmAppointments
            ? true
            : appointment.isConfirmed,
      );

      final isDuplicate = await _hasCustomerConflict(
        userId: ownedAppointment.userId,
        dateKey: ownedAppointment.dateKey,
        appointmentTime: ownedAppointment.appointmentTime,
        durationMinutes: ownedAppointment.durationMinutes,
      );
      if (isDuplicate) {
        return const RepositoryResult.failure(
          'An active appointment already exists for this customer during that time.',
        );
      }

      if (ownedAppointment.staffId.isNotEmpty) {
        final staffConflict = await validateStaffAvailability(
          staffId: ownedAppointment.staffId,
          date: ownedAppointment.appointmentDate,
          dateKey: ownedAppointment.dateKey,
          appointmentTime: ownedAppointment.appointmentTime,
          durationMinutes: ownedAppointment.durationMinutes,
        );
        if (staffConflict != null) {
          return RepositoryResult.failure(staffConflict);
        }
      }

      final receipt = ownedAppointment.receiptNumber.isNotEmpty
          ? ownedAppointment.receiptNumber
          : 'HEER-${DateTime.now().millisecondsSinceEpoch}';
      final toSave = ownedAppointment.copyWith(receiptNumber: receipt);

      final docRef = await _appointmentsRef.add(toSave.toMap(isNew: true));

      await _syncBusySlot(
        appointmentId: docRef.id,
        staffId: toSave.staffId,
        dateKey: toSave.dateKey,
        appointmentTime: toSave.appointmentTime,
        durationMinutes: toSave.durationMinutes,
        status: toSave.appointmentStatus,
        userId: toSave.userId,
      );

      // Create corresponding transaction record in Firestore.
      await _txRef.add({
        'receiptNumber': receipt,
        'userId': toSave.userId,
        'customerName': toSave.customerName,
        'appointmentId': docRef.id,
        'purchasedPackageId': '',
        'itemType': 'appointment',
        'serviceName': toSave.serviceName,
        'categoryName': toSave.serviceCategory,
        'method': toSave.paymentMethod,
        'amount': toSave.price.round(),
        'paidAmount': toSave.paymentStatus == PaymentStatus.paid
            ? toSave.price.round()
            : toSave.paidAmount.round(),
        'status': toSave.paymentStatus,
        'date': Timestamp.fromDate(DateTime.now()),
        'notes': 'Appointment booking',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await AuditLogRepository.instance.log(
        action: 'CREATE_APPOINTMENT',
        targetType: 'appointment',
        targetId: docRef.id,
        details:
            '${toSave.customerName} booked ${toSave.serviceName} on ${toSave.dateKey} at ${toSave.appointmentTime}',
      );

      return RepositoryResult.ok(toSave.copyWith(id: docRef.id));
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(_friendlyFirestoreError(e));
    } catch (_) {
      return const RepositoryResult.failure(
        'Failed to create appointment. Please check your connection and try again.',
      );
    }
  }

  /// Updates an existing appointment document in Firestore with conflict checks.
  Future<RepositoryResult<void>> updateAppointment(
    AppointmentModel appointment,
  ) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return const RepositoryResult.failure(
          'You must be logged in to update an appointment.',
        );
      }
      if (appointment.id.isEmpty) {
        return const RepositoryResult.failure('Invalid appointment ID.');
      }

      final scheduleErr = await _validateSalonSchedule(appointment);
      if (scheduleErr != null) {
        return RepositoryResult.failure(scheduleErr);
      }

      final isDuplicate = await _hasCustomerConflict(
        userId: appointment.userId.isNotEmpty ? appointment.userId : user.uid,
        dateKey: appointment.dateKey,
        appointmentTime: appointment.appointmentTime,
        durationMinutes: appointment.durationMinutes,
        excludeId: appointment.id,
      );
      if (isDuplicate) {
        return const RepositoryResult.failure(
          'Another active appointment already exists at this date and time.',
        );
      }

      if (appointment.staffId.isNotEmpty) {
        final staffConflict = await validateStaffAvailability(
          staffId: appointment.staffId,
          date: appointment.appointmentDate,
          dateKey: appointment.dateKey,
          appointmentTime: appointment.appointmentTime,
          durationMinutes: appointment.durationMinutes,
          excludeAppointmentId: appointment.id,
        );
        if (staffConflict != null) {
          return RepositoryResult.failure(staffConflict);
        }
      }

      await _appointmentsRef
          .doc(appointment.id)
          .update(appointment.toMap(isNew: false));

      await _syncBusySlot(
        appointmentId: appointment.id,
        staffId: appointment.staffId,
        dateKey: appointment.dateKey,
        appointmentTime: appointment.appointmentTime,
        durationMinutes: appointment.durationMinutes,
        status: appointment.appointmentStatus,
        userId: appointment.userId,
      );

      await AuditLogRepository.instance.log(
        action: 'UPDATE_APPOINTMENT',
        targetType: 'appointment',
        targetId: appointment.id,
        details:
            'Updated ${appointment.serviceName} (${appointment.dateKey} ${appointment.appointmentTime})',
      );

      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(_friendlyFirestoreError(e));
    } catch (_) {
      return const RepositoryResult.failure(
        'Failed to update appointment. Please try again.',
      );
    }
  }

  /// Assigns a staff member to an appointment after checking schedule conflicts.
  Future<RepositoryResult<void>> assignStaff({
    required AppointmentModel appointment,
    StaffMemberModel? staff,
  }) async {
    try {
      if (staff != null) {
        final conflict = await validateStaffAvailability(
          staffId: staff.id,
          date: appointment.appointmentDate,
          dateKey: appointment.dateKey,
          appointmentTime: appointment.appointmentTime,
          durationMinutes: appointment.durationMinutes,
          excludeAppointmentId: appointment.id,
        );
        if (conflict != null) {
          return RepositoryResult.failure(conflict);
        }
      }

      await _appointmentsRef.doc(appointment.id).update({
        'staffId': staff?.id ?? '',
        'staffUid': staff?.uid ?? '',
        'staffName': staff?.name ?? '',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await _syncBusySlot(
        appointmentId: appointment.id,
        staffId: staff?.id ?? '',
        dateKey: appointment.dateKey,
        appointmentTime: appointment.appointmentTime,
        durationMinutes: appointment.durationMinutes,
        status: appointment.appointmentStatus,
        userId: appointment.userId,
      );

      await AuditLogRepository.instance.log(
        action: 'ASSIGN_STAFF',
        targetType: 'appointment',
        targetId: appointment.id,
        details: staff == null
            ? 'Unassigned staff from ${appointment.serviceName}'
            : 'Assigned ${staff.name} to ${appointment.customerName}\'s ${appointment.serviceName}',
      );

      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(_friendlyFirestoreError(e));
    } catch (_) {
      return const RepositoryResult.failure('Failed to assign staff.');
    }
  }

  /// Updates appointment status and notifies the customer.
  Future<RepositoryResult<void>> updateAppointmentStatus({
    required AppointmentModel appointment,
    required String newStatus,
  }) async {
    try {
      await _appointmentsRef.doc(appointment.id).update({
        'appointmentStatus': newStatus,
        'isConfirmed': newStatus == AppointmentStatus.upcoming ||
            newStatus == AppointmentStatus.completed,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await _syncBusySlot(
        appointmentId: appointment.id,
        staffId: appointment.staffId,
        dateKey: appointment.dateKey,
        appointmentTime: appointment.appointmentTime,
        durationMinutes: appointment.durationMinutes,
        status: newStatus,
        userId: appointment.userId,
      );

      if (appointment.userId.isNotEmpty) {
        await NotificationRepository.instance.sendNotification(
          title: 'Appointment $newStatus',
          message:
              'Your ${appointment.serviceName} appointment on ${HeerFormatters.longDate(appointment.appointmentDate)} at ${appointment.appointmentTime} is now $newStatus.',
          audience: 'Individual',
          targetUserId: appointment.userId,
          targetUserName: appointment.customerName,
          category: 'Appointment',
        );
      }

      await AuditLogRepository.instance.log(
        action: 'UPDATE_APPOINTMENT_STATUS',
        targetType: 'appointment',
        targetId: appointment.id,
        details:
            'Marked ${appointment.customerName}\'s ${appointment.serviceName} as $newStatus',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(_friendlyFirestoreError(e));
    } catch (_) {
      return const RepositoryResult.failure(
        'Failed to update appointment status.',
      );
    }
  }

  /// Partial update for admin/staff status, payment status, or notes.
  Future<RepositoryResult<void>> updateAppointmentFields(
    String appointmentId,
    Map<String, dynamic> fields,
  ) async {
    try {
      if (_auth.currentUser == null) {
        return const RepositoryResult.failure('Authentication required.');
      }
      await _appointmentsRef.doc(appointmentId).update({
        ...fields,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(_friendlyFirestoreError(e));
    } catch (_) {
      return const RepositoryResult.failure(
        'Failed to update appointment details.',
      );
    }
  }

  /// Deletes the selected appointment document from Firestore.
  Future<RepositoryResult<void>> deleteAppointment(String appointmentId) async {
    try {
      if (_auth.currentUser == null) {
        return const RepositoryResult.failure(
          'You must be logged in to delete an appointment.',
        );
      }
      if (appointmentId.isEmpty) {
        return const RepositoryResult.failure('Invalid appointment ID.');
      }
      await _appointmentsRef.doc(appointmentId).delete();
      await _busySlotsRef.doc(appointmentId).delete();
      await AuditLogRepository.instance.log(
        action: 'DELETE_APPOINTMENT',
        targetType: 'appointment',
        targetId: appointmentId,
        details: 'Deleted appointment $appointmentId',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(_friendlyFirestoreError(e));
    } catch (_) {
      return const RepositoryResult.failure(
        'Failed to delete appointment. Please try again.',
      );
    }
  }

  String _friendlyFirestoreError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Permission denied. You are not authorized to perform this action.';
      case 'unavailable':
      case 'network-request-failed':
        return 'Network unavailable. Please check your internet connection.';
      case 'not-found':
        return 'Appointment record was not found.';
      case 'unauthenticated':
        return 'Your session expired. Please log in again.';
      default:
        return e.message ?? 'A Firestore error occurred (${e.code}).';
    }
  }
}
