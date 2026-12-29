import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/service_models.dart';
import 'appointment_repository.dart';
import 'audit_log_repository.dart';

/// Firestore CRUD & real-time streams for salon services (`services` collection).
class ServiceRepository {
  ServiceRepository._();

  static final ServiceRepository instance = ServiceRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _firestore.collection('services');

  Stream<List<ServiceItemModel>> streamServices({
    String? categoryId,
    String? subcategoryId,
    bool activeOnly = false,
  }) {
    return _ref.snapshots().map((snap) {
      final list = snap.docs.map(ServiceItemModel.fromDocument).where((s) {
        if (activeOnly && !s.active) return false;
        if (categoryId != null &&
            categoryId.isNotEmpty &&
            s.categoryId != categoryId) {
          return false;
        }
        if (subcategoryId != null &&
            subcategoryId.isNotEmpty &&
            s.subcategoryId != subcategoryId) {
          return false;
        }
        return true;
      }).toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    });
  }

  Future<RepositoryResult<ServiceItemModel>> saveService(
    ServiceItemModel service,
  ) async {
    try {
      final nameLower = service.name.trim().toLowerCase();
      if (nameLower.isEmpty) {
        return const RepositoryResult.failure('Service name is required.');
      }
      if (service.categoryId.isEmpty || service.subcategoryId.isEmpty) {
        return const RepositoryResult.failure(
          'Service must belong to a main category and subcategory.',
        );
      }
      if (service.price <= 0 || service.durationMinutes <= 0) {
        return const RepositoryResult.failure(
          'Price and duration must be greater than zero.',
        );
      }

      final dupCheck = await _ref
          .where('categoryId', isEqualTo: service.categoryId)
          .where('nameLower', isEqualTo: nameLower)
          .get();
      for (final doc in dupCheck.docs) {
        if (doc.id != service.id) {
          return const RepositoryResult.failure(
            'A service with this name already exists in this category.',
          );
        }
      }

      if (service.id.isEmpty) {
        final docRef = await _ref.add(service.toMap(isNew: true));
        await AuditLogRepository.instance.log(
          action: 'CREATE_SERVICE',
          targetType: 'service',
          targetId: docRef.id,
          details:
              'Created "${service.name.trim()}" (${service.categoryName} > ${service.subcategoryName})',
        );
        return RepositoryResult.ok(service.copyWith(id: docRef.id));
      } else {
        await _ref.doc(service.id).update(service.toMap(isNew: false));
        await AuditLogRepository.instance.log(
          action: 'UPDATE_SERVICE',
          targetType: 'service',
          targetId: service.id,
          details: 'Updated "${service.name.trim()}"',
        );
        return RepositoryResult.ok(service);
      }
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        'Firebase [${e.code}]: ${e.message ?? 'Could not save service.'}',
      );
    } catch (e) {
      return RepositoryResult.failure('Could not save service: $e');
    }
  }

  Future<RepositoryResult<void>> updateServiceFlags(
    String id, {
    bool? active,
    bool? available,
  }) async {
    try {
      await _ref.doc(id).update({
        if (active != null) 'active': active,
        if (available != null) 'available': available,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Could not update service.');
    } catch (_) {
      return const RepositoryResult.failure('Could not update service.');
    }
  }

  Future<RepositoryResult<void>> deleteService(ServiceItemModel service) async {
    try {
      await _ref.doc(service.id).delete();
      await AuditLogRepository.instance.log(
        action: 'DELETE_SERVICE',
        targetType: 'service',
        targetId: service.id,
        details: 'Deleted service "${service.name}"',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Could not delete service.');
    } catch (_) {
      return const RepositoryResult.failure('Could not delete service.');
    }
  }
}
