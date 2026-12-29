import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/service_models.dart';
import 'audit_log_repository.dart';
import 'auth_service.dart';

/// Result of running the idempotent one-time catalogue initializer.
class CatalogInitResult {
  final bool success;
  final bool alreadyInitialized;
  final int categoriesCreated;
  final int subcategoriesCreated;
  final int servicesCreated;
  final int skippedExisting;
  final String message;

  const CatalogInitResult({
    required this.success,
    this.alreadyInitialized = false,
    this.categoriesCreated = 0,
    this.subcategoriesCreated = 0,
    this.servicesCreated = 0,
    this.skippedExisting = 0,
    required this.message,
  });
}

/// Secure, idempotent one-time initializer for the approved HEER Beauty Saloon
/// catalogue (7 main categories, 11 subcategories, and initial approved services).
///
/// Safety guarantees:
/// - Only Owner or Admin/Manager accounts are permitted to run initialization.
/// - Uses stable deterministic document IDs so duplicates cannot be created.
/// - Never overwrites existing documents (Owner edits are strictly preserved).
/// - Records completion status in `settings/catalogInit`.
/// - Never creates fake customers, staff, appointments, payments, or reviews.
class CatalogInitializer {
  CatalogInitializer._();

  static final CatalogInitializer instance = CatalogInitializer._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _statusRef =>
      _firestore.collection('settings').doc('catalogInit');

  CollectionReference<Map<String, dynamic>> get _catRef =>
      _firestore.collection('categories');

  CollectionReference<Map<String, dynamic>> get _subRef =>
      _firestore.collection('subcategories');

  CollectionReference<Map<String, dynamic>> get _svcRef =>
      _firestore.collection('services');

  static String slugify(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'&'), 'and')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  static String categoryDocId(String categoryName) =>
      'cat_${slugify(categoryName)}';

  static String subcategoryDocId(String categoryName, String subcategoryName) =>
      'sub_${slugify(categoryName)}_${slugify(subcategoryName)}';

  static String serviceDocId(
    String categoryName,
    String subcategoryName,
    String serviceName,
  ) =>
      'svc_${slugify(categoryName)}_${slugify(subcategoryName)}_${slugify(serviceName)}';

  /// Returns true if `settings/catalogInit` already marks initialization complete.
  Future<bool> isInitialized() async {
    try {
      final doc = await _statusRef.get();
      return doc.exists && doc.data()?['initialized'] == true;
    } catch (_) {
      return false;
    }
  }

  /// Safely initializes missing approved categories, subcategories, and services.
  /// Set [verifyMissingOnly] to true to repair a partial initialization without
  /// overwriting any existing records.
  Future<CatalogInitResult> initializeApprovedCatalog({
    bool verifyMissingOnly = false,
  }) async {
    final user = AuthService.instance.currentUser;
    if (user == null) {
      return const CatalogInitResult(
        success: false,
        message: 'You must be signed in as Owner or Admin to initialize the catalogue.',
      );
    }

    final role = await AuthService.instance.getCurrentUserRole();
    if (!UserRoles.isAdminOrOwner(role)) {
      return const CatalogInitResult(
        success: false,
        message: 'Permission denied. Only Owner or Admin/Manager can initialize the catalogue.',
      );
    }

    try {
      final statusSnap = await _statusRef.get();
      if (!verifyMissingOnly &&
          statusSnap.exists &&
          statusSnap.data()?['initialized'] == true) {
        return const CatalogInitResult(
          success: true,
          alreadyInitialized: true,
          message: 'Initial salon catalogue is already initialized in Firestore.',
        );
      }

      int catsCreated = 0;
      int subsCreated = 0;
      int svcsCreated = 0;
      int skipped = 0;

      final existingCatsSnap = await _catRef.get();
      final existingSubsSnap = await _subRef.get();
      final existingSvcsSnap = await _svcRef.get();

      final catIdsByLower = <String, String>{
        for (final d in existingCatsSnap.docs)
          ((d.data()['nameLower'] as String?) ??
              (d.data()['name'] as String? ?? '').trim().toLowerCase()): d.id,
      };
      final subIdsByKey = <String, String>{
        for (final d in existingSubsSnap.docs)
          '${d.data()['categoryId']}::${((d.data()['nameLower'] as String?) ?? (d.data()['name'] as String? ?? '').trim().toLowerCase())}':
              d.id,
      };
      final svcIdsByKey = <String, String>{
        for (final d in existingSvcsSnap.docs)
          '${d.data()['categoryId']}::${((d.data()['nameLower'] as String?) ?? (d.data()['name'] as String? ?? '').trim().toLowerCase())}':
              d.id,
      };

      final batch = _firestore.batch();
      int ops = 0;

      for (int cIdx = 0; cIdx < ApprovedServiceCatalog.categories.length; cIdx++) {
        final catTpl = ApprovedServiceCatalog.categories[cIdx];
        final catLower = catTpl.name.trim().toLowerCase();
        String catId = catIdsByLower[catLower] ?? categoryDocId(catTpl.name);

        if (catIdsByLower.containsKey(catLower)) {
          skipped++;
        } else {
          final ref = _catRef.doc(catId);
          batch.set(ref, {
            'name': catTpl.name.trim(),
            'nameLower': catLower,
            'description': catTpl.description.trim(),
            'imageUrl': catTpl.suggestedImage,
            'active': true,
            'sortOrder': cIdx,
            'isInitialCatalog': true,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
          catIdsByLower[catLower] = catId;
          catsCreated++;
          ops++;
        }

        for (int sIdx = 0; sIdx < catTpl.subcategories.length; sIdx++) {
          final subTpl = catTpl.subcategories[sIdx];
          final subLower = subTpl.name.trim().toLowerCase();
          final subKey = '$catId::$subLower';
          String subId =
              subIdsByKey[subKey] ?? subcategoryDocId(catTpl.name, subTpl.name);

          if (subIdsByKey.containsKey(subKey)) {
            skipped++;
          } else {
            final ref = _subRef.doc(subId);
            batch.set(ref, {
              'categoryId': catId,
              'categoryName': catTpl.name.trim(),
              'name': subTpl.name.trim(),
              'nameLower': subLower,
              'description': subTpl.description.trim(),
              'imageUrl': subTpl.suggestedImage,
              'active': true,
              'sortOrder': sIdx,
              'isInitialCatalog': true,
              'createdAt': FieldValue.serverTimestamp(),
              'updatedAt': FieldValue.serverTimestamp(),
            });
            subIdsByKey[subKey] = subId;
            subsCreated++;
            ops++;
          }

          for (final svcTpl in subTpl.services) {
            final svcLower = svcTpl.name.trim().toLowerCase();
            final svcKey = '$catId::$svcLower';
            final svcId = serviceDocId(catTpl.name, subTpl.name, svcTpl.name);

            if (svcIdsByKey.containsKey(svcKey)) {
              skipped++;
            } else {
              final ref = _svcRef.doc(svcId);
              batch.set(ref, {
                'categoryId': catId,
                'categoryName': catTpl.name.trim(),
                'subcategoryId': subId,
                'subcategoryName': subTpl.name.trim(),
                'name': svcTpl.name.trim(),
                'nameLower': svcLower,
                'description': svcTpl.description.trim(),
                'price': 0,
                'durationMinutes': svcTpl.suggestedDurationMinutes,
                'imageUrl': svcTpl.suggestedImage,
                'active': true,
                'available': true,
                'isInitialCatalog': true,
                'createdAt': FieldValue.serverTimestamp(),
                'updatedAt': FieldValue.serverTimestamp(),
              });
              svcIdsByKey[svcKey] = svcId;
              svcsCreated++;
              ops++;
            }
          }
        }
      }

      batch.set(
        _statusRef,
        {
          'initialized': true,
          'version': 1,
          'initializedByUid': user.uid,
          'lastRunCategoriesCreated': catsCreated,
          'lastRunSubcategoriesCreated': subsCreated,
          'lastRunServicesCreated': svcsCreated,
          'updatedAt': FieldValue.serverTimestamp(),
          if (!statusSnap.exists) 'initializedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      ops++;

      if (ops > 0) {
        await batch.commit();
      }

      await AuditLogRepository.instance.log(
        action: 'INIT_CATALOG',
        targetType: 'catalog',
        targetId: 'catalogInit',
        details:
            'Initialized catalogue: +$catsCreated categories, +$subsCreated subcategories, +$svcsCreated services ($skipped existing preserved).',
      );

      final message = (catsCreated == 0 && subsCreated == 0 && svcsCreated == 0)
          ? 'Catalogue is already up to date ($skipped existing records preserved).'
          : 'Initialized $catsCreated categories, $subsCreated subcategories, and $svcsCreated services ($skipped existing preserved).';

      return CatalogInitResult(
        success: true,
        categoriesCreated: catsCreated,
        subcategoriesCreated: subsCreated,
        servicesCreated: svcsCreated,
        skippedExisting: skipped,
        message: message,
      );
    } on FirebaseException catch (e) {
      return CatalogInitResult(
        success: false,
        message: 'Firebase [${e.code}]: ${e.message ?? 'Catalogue initialization failed.'}',
      );
    } catch (e) {
      return CatalogInitResult(
        success: false,
        message: 'Catalogue initialization failed: $e',
      );
    }
  }
}
