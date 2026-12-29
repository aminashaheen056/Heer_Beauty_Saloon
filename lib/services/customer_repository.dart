import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/customer_model.dart';
import 'appointment_repository.dart';
import 'audit_log_repository.dart';
import 'auth_service.dart';

/// Repository for customer accounts (`users` collection where `role == 'customer'`).
/// Never generates fake customer profiles.
class CustomerRepository {
  CustomerRepository._();

  static final CustomerRepository instance = CustomerRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  Stream<List<CustomerModel>> streamCustomers() {
    return _usersRef
        .where('role', isEqualTo: UserRoles.customer)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(CustomerModel.fromDocument).toList();
      list.sort((a, b) {
        final at = a.createdAt ?? DateTime(2000);
        final bt = b.createdAt ?? DateTime(2000);
        return bt.compareTo(at);
      });
      return list;
    });
  }

  Stream<CustomerModel?> streamCustomer(String uid) {
    if (uid.isEmpty) return Stream.value(null);
    return _usersRef.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return CustomerModel.fromDocument(doc);
    });
  }

  Stream<List<String>> streamCurrentUserFavourites() {
    final uid = _auth.currentUser?.uid ?? '';
    if (uid.isEmpty) return Stream.value(const []);
    return _usersRef.doc(uid).snapshots().map((doc) {
      return List<String>.from(doc.data()?['favouriteServices'] ?? const []);
    });
  }

  Future<void> toggleFavouriteService(String serviceName) async {
    final uid = _auth.currentUser?.uid ?? '';
    if (uid.isEmpty) return;
    final docRef = _usersRef.doc(uid);
    final doc = await docRef.get();
    final current =
        List<String>.from(doc.data()?['favouriteServices'] ?? const []);
    if (current.contains(serviceName)) {
      current.remove(serviceName);
    } else {
      current.add(serviceName);
    }
    await docRef.set({
      'favouriteServices': current,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<RepositoryResult<void>> updateProfile({
    required String uid,
    required String fullName,
    required String phone,
    required String address,
  }) async {
    try {
      if (uid.isEmpty) {
        return const RepositoryResult.failure('User not found.');
      }
      await _usersRef.doc(uid).update({
        'fullName': fullName.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (_auth.currentUser?.uid == uid) {
        await _auth.currentUser?.updateDisplayName(fullName.trim());
      }
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Could not update profile.');
    } catch (_) {
      return const RepositoryResult.failure('Could not update profile.');
    }
  }

  Future<RepositoryResult<void>> setBlocked({
    required String uid,
    required bool blocked,
    required String customerName,
  }) async {
    try {
      await _usersRef.doc(uid).update({
        'blocked': blocked,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await AuditLogRepository.instance.log(
        action: blocked ? 'BLOCK_CUSTOMER' : 'UNBLOCK_CUSTOMER',
        targetType: 'customer',
        targetId: uid,
        details: '${blocked ? 'Blocked' : 'Unblocked'} $customerName',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not update customer status.',
      );
    } catch (_) {
      return const RepositoryResult.failure('Could not update customer status.');
    }
  }

  Future<RepositoryResult<void>> updateNotificationPreference(
    bool enabled,
  ) async {
    final uid = _auth.currentUser?.uid ?? '';
    if (uid.isEmpty) return const RepositoryResult.failure('Not signed in.');
    try {
      await _usersRef.doc(uid).update({
        'notificationsEnabled': enabled,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Update failed.');
    }
  }
}
