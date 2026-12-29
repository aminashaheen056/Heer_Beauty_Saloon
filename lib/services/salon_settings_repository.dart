import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/salon_settings_model.dart';
import 'appointment_repository.dart';
import 'audit_log_repository.dart';

/// Repository for Owner-configured salon settings and role permissions.
class SalonSettingsRepository {
  SalonSettingsRepository._();

  static final SalonSettingsRepository instance = SalonSettingsRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _salonDoc =>
      _firestore.collection('settings').doc('salon');

  DocumentReference<Map<String, dynamic>> get _permissionsDoc =>
      _firestore.collection('settings').doc('permissions');

  Stream<SalonSettings> streamSettings() {
    return _salonDoc.snapshots().map(
          (doc) => SalonSettings.fromMap(doc.data()),
        );
  }

  Future<SalonSettings> getSettings() async {
    final doc = await _salonDoc.get();
    return SalonSettings.fromMap(doc.data());
  }

  Future<RepositoryResult<void>> saveSettings(
    SalonSettings settings, {
    String auditSummary = 'Updated salon configuration',
  }) async {
    try {
      await _salonDoc.set(settings.toMap(), SetOptions(merge: true));
      await AuditLogRepository.instance.log(
        action: 'UPDATE_SETTINGS',
        targetType: 'settings',
        targetId: 'salon',
        details: auditSummary,
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(e.message ?? 'Could not save settings.');
    } catch (_) {
      return const RepositoryResult.failure('Could not save settings.');
    }
  }

  Stream<RolePermissionsConfig> streamPermissions() {
    return _permissionsDoc.snapshots().map(
          (doc) => RolePermissionsConfig.fromMap(doc.data()),
        );
  }

  Future<RolePermissionsConfig> getPermissions() async {
    try {
      final doc = await _permissionsDoc.get();
      return RolePermissionsConfig.fromMap(doc.data());
    } catch (_) {
      return const RolePermissionsConfig();
    }
  }

  Future<RepositoryResult<void>> savePermissions(
    RolePermissionsConfig config,
  ) async {
    try {
      await _permissionsDoc.set(config.toMap(), SetOptions(merge: true));
      await AuditLogRepository.instance.log(
        action: 'UPDATE_PERMISSIONS',
        targetType: 'permissions',
        targetId: 'permissions',
        details: 'Updated role permissions for Admin/Manager and Staff',
      );
      return const RepositoryResult.ok();
    } on FirebaseException catch (e) {
      return RepositoryResult.failure(
        e.message ?? 'Could not save permissions.',
      );
    } catch (_) {
      return const RepositoryResult.failure('Could not save permissions.');
    }
  }
}
