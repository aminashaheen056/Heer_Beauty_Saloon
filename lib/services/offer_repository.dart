import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/gallery_offer_notification_models.dart';
import 'appointment_repository.dart';
import 'audit_log_repository.dart';

/// Firestore CRUD & streams for Offers & Discounts (`offers` collection).
class OfferRepository {
  OfferRepository._();

  static final OfferRepository instance = OfferRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _firestore.collection('offers');

  Stream<List<OfferItemModel>> streamOffers({bool activeOnly = false}) {
    return _ref.snapshots().map((snap) {
      final list = snap.docs
          .map(OfferItemModel.fromDocument)
          .where((o) => !activeOnly || (o.active && !o.expired))
          .toList();
      list.sort((a, b) => b.validUntil.compareTo(a.validUntil));
      return list;
    });
  }

  Future<RepositoryResult<void>> saveOffer(OfferItemModel offer) async {
    try {
      if (offer.title.trim().isEmpty ||
          offer.discountPercent < 1 ||
          offer.discountPercent > 100) {
        return const RepositoryResult.failure(
          'Offer title and discount (1-100%) are required.',
        );
      }
      if (offer.id.isEmpty) {
        final docRef = await _ref.add(offer.toMap(isNew: true));
        await AuditLogRepository.instance.log(
          action: 'CREATE_OFFER',
          targetType: 'offer',
          targetId: docRef.id,
          details:
              'Created "${offer.title.trim()}" (${offer.discountPercent}% OFF)',
        );
      } else {
        await _ref.doc(offer.id).update(offer.toMap(isNew: false));
        await AuditLogRepository.instance.log(
          action: 'UPDATE_OFFER',
          targetType: 'offer',
          targetId: offer.id,
          details: 'Updated "${offer.title.trim()}"',
        );
      }
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Could not save offer.');
    } catch (_) {
      return const RepositoryResult.failure('Could not save offer.');
    }
  }

  Future<RepositoryResult<void>> toggleActive(String id, bool active) async {
    try {
      await _ref.doc(id).update({
        'active': active,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Could not update offer.');
    }
  }

  Future<RepositoryResult<void>> deleteOffer(OfferItemModel offer) async {
    try {
      await _ref.doc(offer.id).delete();
      await AuditLogRepository.instance.log(
        action: 'DELETE_OFFER',
        targetType: 'offer',
        targetId: offer.id,
        details: 'Deleted offer "${offer.title}"',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Could not delete offer.');
    } catch (_) {
      return const RepositoryResult.failure('Could not delete offer.');
    }
  }
}
