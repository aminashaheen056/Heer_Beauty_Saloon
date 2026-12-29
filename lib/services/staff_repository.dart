import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import '../models/staff_model.dart';
import 'appointment_repository.dart';
import 'audit_log_repository.dart';
import 'auth_service.dart';

/// Firestore CRUD, streams & privileged provisioning for `staff` collection.
/// Never seeds dummy staff records.
class StaffRepository {
  StaffRepository._();

  static final StaffRepository instance = StaffRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _firestore.collection('staff');

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  Stream<List<StaffMemberModel>> streamStaff({bool activeOnly = false}) {
    return _ref.snapshots().map((snap) {
      final list = snap.docs
          .map(StaffMemberModel.fromDocument)
          .where((s) => !activeOnly || s.active)
          .toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    });
  }

  /// Streams a single staff record matching [uid] or doc ID.
  Stream<StaffMemberModel?> streamStaffForUid(String uid) {
    if (uid.isEmpty) return Stream.value(null);
    return _ref.where('uid', isEqualTo: uid).limit(1).snapshots().map((snap) {
      if (snap.docs.isEmpty) return null;
      return StaffMemberModel.fromDocument(snap.docs.first);
    });
  }

  /// Saves or updates a staff member. When [loginPassword] is provided for a new
  /// staff member, provisions a Firebase Auth user via an isolated secondary
  /// [FirebaseApp] so the Owner/Admin session is never interrupted.
  Future<RepositoryResult<StaffMemberModel>> saveStaff(
    StaffMemberModel staff, {
    String? loginPassword,
  }) async {
    try {
      if (staff.name.trim().isEmpty) {
        return const RepositoryResult.failure('Staff name is required.');
      }
      if (staff.role != UserRoles.owner &&
          staff.role != UserRoles.admin &&
          staff.role != UserRoles.staff) {
        return const RepositoryResult.failure('Invalid staff role selected.');
      }

      String uid = staff.uid;
      if (staff.id.isEmpty &&
          loginPassword != null &&
          loginPassword.trim().isNotEmpty) {
        uid = await _provisionAuthAccount(
          email: staff.email.trim().toLowerCase(),
          password: loginPassword.trim(),
          displayName: staff.name.trim(),
        );
      }

      final payload = staff.copyWith(uid: uid);

      if (staff.id.isEmpty) {
        final docRef = uid.isNotEmpty
            ? _ref.doc(uid)
            : _ref.doc();
        await docRef.set(payload.toMap(isNew: true));

        if (uid.isNotEmpty) {
          await _usersRef.doc(uid).set({
            'uid': uid,
            'fullName': staff.name.trim(),
            'email': staff.email.trim().toLowerCase(),
            'phone': staff.phone.trim(),
            'role': staff.role,
            'blocked': !staff.active,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }

        await AuditLogRepository.instance.log(
          action: 'CREATE_STAFF',
          targetType: 'staff',
          targetId: docRef.id,
          details: 'Added ${staff.name.trim()} (${UserRoles.label(staff.role)})',
        );
        return RepositoryResult.ok(payload.copyWith(id: docRef.id));
      } else {
        await _ref.doc(staff.id).update(payload.toMap(isNew: false));
        if (uid.isNotEmpty) {
          await _usersRef.doc(uid).set({
            'fullName': staff.name.trim(),
            'email': staff.email.trim().toLowerCase(),
            'phone': staff.phone.trim(),
            'role': staff.role,
            'blocked': !staff.active,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
        await AuditLogRepository.instance.log(
          action: 'UPDATE_STAFF',
          targetType: 'staff',
          targetId: staff.id,
          details: 'Updated ${staff.name.trim()} (${UserRoles.label(staff.role)})',
        );
        return RepositoryResult.ok(payload);
      }
    } on FirebaseAuthException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not create staff login account.',
      );
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Could not save staff.');
    } catch (e) {
      return RepositoryResult.failure('Could not save staff: $e');
    }
  }

  Future<String> _provisionAuthAccount({
    required String email,
    required String password,
    required String displayName,
  }) async {
    FirebaseApp? secondary;
    try {
      secondary = await Firebase.initializeApp(
        name: 'staffProvisioning_${DateTime.now().millisecondsSinceEpoch}',
        options: DefaultFirebaseOptions.currentPlatform,
      );
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondary);
      final cred = await secondaryAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = cred.user;
      if (user != null) {
        await user.updateDisplayName(displayName);
      }
      final uid = user?.uid ?? '';
      await secondaryAuth.signOut();
      return uid;
    } finally {
      if (secondary != null) {
        try {
          await secondary.delete();
        } catch (_) {}
      }
    }
  }

  Future<RepositoryResult<void>> updateAvailability({
    required String staffId,
    bool? onDuty,
    List<String>? workingDays,
    String? startTime,
    String? endTime,
    bool? active,
  }) async {
    try {
      await _ref.doc(staffId).update({
        if (onDuty != null) 'onDuty': onDuty,
        if (workingDays != null) 'workingDays': workingDays,
        if (startTime != null) 'startTime': startTime,
        if (endTime != null) 'endTime': endTime,
        if (active != null) 'active': active,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await AuditLogRepository.instance.log(
        action: 'UPDATE_STAFF_AVAILABILITY',
        targetType: 'staff',
        targetId: staffId,
        details: 'Updated availability / active status',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not update staff availability.',
      );
    } catch (_) {
      return const RepositoryResult.failure(
        'Could not update staff availability.',
      );
    }
  }

  Future<RepositoryResult<void>> deleteStaff(StaffMemberModel staff) async {
    try {
      // Unassign open appointments assigned to this staff member.
      final openAppts = await _firestore
          .collection('appointments')
          .where('staffId', isEqualTo: staff.id)
          .get();
      final batch = _firestore.batch();
      for (final doc in openAppts.docs) {
        final st = doc.data()['appointmentStatus'] as String? ?? '';
        if (st == 'Pending' || st == 'Upcoming') {
          batch.update(doc.reference, {
            'staffId': '',
            'staffUid': '',
            'staffName': '',
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }
      batch.delete(_ref.doc(staff.id));
      await batch.commit();

      await AuditLogRepository.instance.log(
        action: 'DELETE_STAFF',
        targetType: 'staff',
        targetId: staff.id,
        details: 'Deleted staff member "${staff.name}"',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Could not delete staff.');
    } catch (_) {
      return const RepositoryResult.failure('Could not delete staff.');
    }
  }
}
