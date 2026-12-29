import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/service_models.dart';
import 'appointment_repository.dart';
import 'audit_log_repository.dart';

/// Firestore CRUD & streams for Main Categories (`categories`) and Subcategories (`subcategories`).
class CategoryRepository {
  CategoryRepository._();

  static final CategoryRepository instance = CategoryRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _catRef =>
      _firestore.collection('categories');

  CollectionReference<Map<String, dynamic>> get _subRef =>
      _firestore.collection('subcategories');

  CollectionReference<Map<String, dynamic>> get _svcRef =>
      _firestore.collection('services');

  Stream<List<ServiceCategoryModel>> streamCategories({bool activeOnly = false}) {
    return _catRef.snapshots().map((snap) {
      final list = snap.docs
          .map(ServiceCategoryModel.fromDocument)
          .where((c) => !activeOnly || c.active)
          .toList();
      list.sort((a, b) {
        final cmp = a.sortOrder.compareTo(b.sortOrder);
        return cmp != 0 ? cmp : a.name.compareTo(b.name);
      });
      return list;
    });
  }

  Stream<List<ServiceSubcategoryModel>> streamSubcategories({
    String? categoryId,
    bool activeOnly = false,
  }) {
    return _subRef.snapshots().map((snap) {
      final list = snap.docs
          .map(ServiceSubcategoryModel.fromDocument)
          .where((s) =>
              (categoryId == null ||
                  categoryId.isEmpty ||
                  s.categoryId == categoryId) &&
              (!activeOnly || s.active))
          .toList();
      list.sort((a, b) {
        final cmp = a.sortOrder.compareTo(b.sortOrder);
        return cmp != 0 ? cmp : a.name.compareTo(b.name);
      });
      return list;
    });
  }

  Future<RepositoryResult<ServiceCategoryModel>> saveCategory(
    ServiceCategoryModel category, {
    String? previousName,
  }) async {
    try {
      final nameLower = category.name.trim().toLowerCase();
      if (nameLower.isEmpty) {
        return const RepositoryResult.failure('Category name is required.');
      }

      final dupCheck =
          await _catRef.where('nameLower', isEqualTo: nameLower).get();
      for (final doc in dupCheck.docs) {
        if (doc.id != category.id) {
          return const RepositoryResult.failure(
            'A main category with this name already exists.',
          );
        }
      }

      if (category.id.isEmpty) {
        final docRef = await _catRef.add(category.toMap(isNew: true));
        await AuditLogRepository.instance.log(
          action: 'CREATE_CATEGORY',
          targetType: 'category',
          targetId: docRef.id,
          details: 'Created category "${category.name.trim()}"',
        );
        return RepositoryResult.ok(category.copyWith(id: docRef.id));
      } else {
        await _catRef.doc(category.id).update(category.toMap(isNew: false));
        // Keep denormalized categoryName on child subcategories and services in sync.
        if (previousName != null && previousName != category.name.trim()) {
          final batch = _firestore.batch();
          final subs =
              await _subRef.where('categoryId', isEqualTo: category.id).get();
          for (final d in subs.docs) {
            batch.update(d.reference, {'categoryName': category.name.trim()});
          }
          final svcs =
              await _svcRef.where('categoryId', isEqualTo: category.id).get();
          for (final d in svcs.docs) {
            batch.update(d.reference, {'categoryName': category.name.trim()});
          }
          await batch.commit();
        }
        await AuditLogRepository.instance.log(
          action: 'UPDATE_CATEGORY',
          targetType: 'category',
          targetId: category.id,
          details: 'Updated category "${category.name.trim()}"',
        );
        return RepositoryResult.ok(category);
      }
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Could not save category.');
    } catch (_) {
      return const RepositoryResult.failure('Could not save category.');
    }
  }

  Future<RepositoryResult<void>> deleteCategory(
    ServiceCategoryModel category,
  ) async {
    try {
      final childSubs =
          await _subRef.where('categoryId', isEqualTo: category.id).limit(1).get();
      if (childSubs.docs.isNotEmpty) {
        return const RepositoryResult.failure(
          'Cannot delete category while it still has subcategories. Remove subcategories first.',
        );
      }
      final childSvcs =
          await _svcRef.where('categoryId', isEqualTo: category.id).limit(1).get();
      if (childSvcs.docs.isNotEmpty) {
        return const RepositoryResult.failure(
          'Cannot delete category while it still has services. Move or delete services first.',
        );
      }
      await _catRef.doc(category.id).delete();
      await AuditLogRepository.instance.log(
        action: 'DELETE_CATEGORY',
        targetType: 'category',
        targetId: category.id,
        details: 'Deleted category "${category.name}"',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Could not delete category.');
    } catch (_) {
      return const RepositoryResult.failure('Could not delete category.');
    }
  }

  Future<RepositoryResult<ServiceSubcategoryModel>> saveSubcategory(
    ServiceSubcategoryModel subcategory, {
    String? previousName,
  }) async {
    try {
      final nameLower = subcategory.name.trim().toLowerCase();
      if (nameLower.isEmpty) {
        return const RepositoryResult.failure('Subcategory name is required.');
      }
      if (subcategory.categoryId.isEmpty) {
        return const RepositoryResult.failure('Select a parent main category.');
      }

      final dupCheck = await _subRef
          .where('categoryId', isEqualTo: subcategory.categoryId)
          .where('nameLower', isEqualTo: nameLower)
          .get();
      for (final doc in dupCheck.docs) {
        if (doc.id != subcategory.id) {
          return const RepositoryResult.failure(
            'This subcategory already exists under the selected category.',
          );
        }
      }

      if (subcategory.id.isEmpty) {
        final docRef = await _subRef.add(subcategory.toMap(isNew: true));
        await AuditLogRepository.instance.log(
          action: 'CREATE_SUBCATEGORY',
          targetType: 'subcategory',
          targetId: docRef.id,
          details:
              'Created subcategory "${subcategory.name.trim()}" under "${subcategory.categoryName}"',
        );
        return RepositoryResult.ok(subcategory.copyWith(id: docRef.id));
      } else {
        await _subRef
            .doc(subcategory.id)
            .update(subcategory.toMap(isNew: false));
        if (previousName != null && previousName != subcategory.name.trim()) {
          final svcs = await _svcRef
              .where('subcategoryId', isEqualTo: subcategory.id)
              .get();
          final batch = _firestore.batch();
          for (final d in svcs.docs) {
            batch.update(
                d.reference, {'subcategoryName': subcategory.name.trim()});
          }
          await batch.commit();
        }
        await AuditLogRepository.instance.log(
          action: 'UPDATE_SUBCATEGORY',
          targetType: 'subcategory',
          targetId: subcategory.id,
          details: 'Updated subcategory "${subcategory.name.trim()}"',
        );
        return RepositoryResult.ok(subcategory);
      }
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not save subcategory.',
      );
    } catch (_) {
      return const RepositoryResult.failure('Could not save subcategory.');
    }
  }

  Future<RepositoryResult<void>> deleteSubcategory(
    ServiceSubcategoryModel subcategory,
  ) async {
    try {
      final childSvcs = await _svcRef
          .where('subcategoryId', isEqualTo: subcategory.id)
          .limit(1)
          .get();
      if (childSvcs.docs.isNotEmpty) {
        return const RepositoryResult.failure(
          'Cannot delete subcategory while it still has services. Move or delete them first.',
        );
      }
      await _subRef.doc(subcategory.id).delete();
      await AuditLogRepository.instance.log(
        action: 'DELETE_SUBCATEGORY',
        targetType: 'subcategory',
        targetId: subcategory.id,
        details: 'Deleted subcategory "${subcategory.name}"',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not delete subcategory.',
      );
    } catch (_) {
      return const RepositoryResult.failure('Could not delete subcategory.');
    }
  }
}
