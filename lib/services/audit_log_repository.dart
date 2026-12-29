import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/gallery_offer_notification_models.dart';

/// Records and streams immutable activity / audit logs (`auditLogs` collection).
class AuditLogRepository {
  AuditLogRepository._();

  static final AuditLogRepository instance = AuditLogRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _firestore.collection('auditLogs');

  Stream<List<AuditLogModel>> streamLogs({int limit = 150}) {
    return _ref
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(AuditLogModel.fromDocument).toList());
  }

  Future<void> log({
    required String action,
    required String targetType,
    String targetId = '',
    String details = '',
    String actorRole = '',
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      String role = actorRole;
      String name = user.displayName?.trim() ?? '';
      if (role.isEmpty || name.isEmpty) {
        final userDoc =
            await _firestore.collection('users').doc(user.uid).get();
        role = role.isEmpty
            ? (userDoc.data()?['role'] as String? ?? 'unknown')
            : role;
        if (name.isEmpty) {
          name = (userDoc.data()?['fullName'] as String?)?.trim() ??
              (user.email ?? 'User');
        }
      }

      await _ref.add({
        'actorUid': user.uid,
        'actorName': name,
        'actorRole': role,
        'action': action,
        'targetType': targetType,
        'targetId': targetId,
        'details': details,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Never block business operations if audit logging fails.
    }
  }
}
