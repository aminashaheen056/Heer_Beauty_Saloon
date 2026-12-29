import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/gallery_offer_notification_models.dart';
import 'appointment_repository.dart';
import 'audit_log_repository.dart';

/// Firestore CRUD & streams for Beauty Gallery (`gallery` collection).
class GalleryRepository {
  GalleryRepository._();

  static final GalleryRepository instance = GalleryRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _firestore.collection('gallery');

  Stream<List<GalleryItemModel>> streamGallery({bool visibleOnly = false}) {
    return _ref.snapshots().map((snap) {
      final list = snap.docs
          .map(GalleryItemModel.fromDocument)
          .where((g) => !visibleOnly || g.visible)
          .toList();
      list.sort((a, b) {
        final cmp = a.sortOrder.compareTo(b.sortOrder);
        if (cmp != 0) return cmp;
        final at = a.createdAt ?? DateTime(2000);
        final bt = b.createdAt ?? DateTime(2000);
        return bt.compareTo(at);
      });
      return list;
    });
  }

  Future<RepositoryResult<void>> saveGalleryItem(GalleryItemModel item) async {
    try {
      if (item.title.trim().isEmpty || item.imageUrl.trim().isEmpty) {
        return const RepositoryResult.failure(
          'Title and image are required.',
        );
      }
      if (item.id.isEmpty) {
        final docRef = await _ref.add(item.toMap(isNew: true));
        await AuditLogRepository.instance.log(
          action: 'CREATE_GALLERY_ITEM',
          targetType: 'gallery',
          targetId: docRef.id,
          details: 'Added gallery item "${item.title.trim()}" (${item.category})',
        );
      } else {
        await _ref.doc(item.id).update(item.toMap(isNew: false));
        await AuditLogRepository.instance.log(
          action: 'UPDATE_GALLERY_ITEM',
          targetType: 'gallery',
          targetId: item.id,
          details: 'Updated gallery item "${item.title.trim()}"',
        );
      }
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not save gallery image.',
      );
    } catch (_) {
      return const RepositoryResult.failure('Could not save gallery image.');
    }
  }

  Future<RepositoryResult<void>> updateVisibility(
    String id,
    bool visible,
  ) async {
    try {
      await _ref.doc(id).update({
        'visible': visible,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Could not update visibility.');
    }
  }

  Future<RepositoryResult<void>> updateOrder(
    List<GalleryItemModel> ordered,
  ) async {
    try {
      final batch = _firestore.batch();
      for (int i = 0; i < ordered.length; i++) {
        batch.update(_ref.doc(ordered[i].id), {
          'sortOrder': i,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Could not reorder gallery.');
    }
  }

  Future<RepositoryResult<void>> deleteGalleryItem(
    GalleryItemModel item,
  ) async {
    try {
      await _ref.doc(item.id).delete();
      await AuditLogRepository.instance.log(
        action: 'DELETE_GALLERY_ITEM',
        targetType: 'gallery',
        targetId: item.id,
        details: 'Deleted gallery item "${item.title}"',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not delete gallery image.',
      );
    } catch (_) {
      return const RepositoryResult.failure('Could not delete gallery image.');
    }
  }
}
