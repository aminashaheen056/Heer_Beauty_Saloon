import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/gallery_offer_notification_models.dart';
import 'appointment_repository.dart';
import 'audit_log_repository.dart';

/// Firestore repository for `notifications` and `contactMessages`.
class NotificationRepository {
  NotificationRepository._();

  static final NotificationRepository instance = NotificationRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _firestore.collection('notifications');

  CollectionReference<Map<String, dynamic>> get _contactRef =>
      _firestore.collection('contactMessages');

  Stream<List<AppNotificationModel>> streamAllNotifications() {
    return _ref.snapshots().map((snap) {
      final list = snap.docs.map(AppNotificationModel.fromDocument).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Stream<List<AppNotificationModel>> streamCustomerNotifications({
    required String uid,
    bool hasPackage = false,
  }) {
    if (uid.isEmpty) return Stream.value(const []);
    return _ref.snapshots().map((snap) {
      final list = snap.docs
          .map(AppNotificationModel.fromDocument)
          .where((n) {
            if (n.audience == 'All Customers') return true;
            if (n.audience == 'Package Holders' && hasPackage) return true;
            if (n.audience == 'Individual' && n.targetUserId == uid) return true;
            return false;
          })
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<RepositoryResult<void>> sendNotification({
    required String title,
    required String message,
    required String audience,
    String targetUserId = '',
    String targetUserName = '',
    String category = 'General',
  }) async {
    try {
      final model = AppNotificationModel(
        id: '',
        title: title,
        message: message,
        audience: audience,
        targetUserId: targetUserId,
        targetUserName: targetUserName,
        category: category,
        createdAt: DateTime.now(),
      );
      final docRef = await _ref.add(model.toMap());
      await AuditLogRepository.instance.log(
        action: 'SEND_NOTIFICATION',
        targetType: 'notification',
        targetId: docRef.id,
        details: 'Sent "$title" to $audience',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not send notification.',
      );
    } catch (_) {
      return const RepositoryResult.failure('Could not send notification.');
    }
  }

  Future<void> markAsRead(String notificationId, String uid) async {
    if (notificationId.isEmpty || uid.isEmpty) return;
    try {
      await _ref.doc(notificationId).update({
        'readBy': FieldValue.arrayUnion([uid]),
      });
    } catch (_) {}
  }

  Future<void> markAllAsRead(
    List<AppNotificationModel> items,
    String uid,
  ) async {
    if (uid.isEmpty) return;
    final batch = _firestore.batch();
    var count = 0;
    for (final n in items) {
      if (!n.isReadBy(uid)) {
        batch.update(_ref.doc(n.id), {
          'readBy': FieldValue.arrayUnion([uid]),
        });
        count++;
      }
    }
    if (count > 0) {
      await batch.commit();
    }
  }

  Future<RepositoryResult<void>> deleteNotification(String id) async {
    try {
      await _ref.doc(id).delete();
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not delete notification.',
      );
    }
  }

  Future<RepositoryResult<void>> submitContactMessage({
    required String userId,
    required String name,
    required String email,
    required String message,
  }) async {
    try {
      await _contactRef.add({
        'userId': userId,
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'message': message.trim(),
        'status': 'Unread',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not submit your message.',
      );
    } catch (_) {
      return const RepositoryResult.failure('Could not submit your message.');
    }
  }
}
