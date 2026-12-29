import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/salon_settings_model.dart';
import '../../services/audit_log_repository.dart';
import '../../services/auth_service.dart';
import '../../services/salon_settings_repository.dart';
import '../admin_theme.dart';

/// Owner-only screen for managing role-based permissions and user roles.
/// Strictly supports Owner, Admin/Manager, Staff/Beautician, and Customer.
class RolesPermissionsScreen extends StatefulWidget {
  const RolesPermissionsScreen({super.key});

  @override
  State<RolesPermissionsScreen> createState() => _RolesPermissionsScreenState();
}

class _RolesPermissionsScreenState extends State<RolesPermissionsScreen> {
  bool _checkingRole = true;
  bool _isOwner = false;

  @override
  void initState() {
    super.initState();
    _verifyOwnerAccess();
  }

  Future<void> _verifyOwnerAccess() async {
    final role = await AuthService.instance.getCurrentUserRole();
    if (!mounted) return;
    setState(() {
      _isOwner = UserRoles.isOwner(role);
      _checkingRole = false;
    });
  }

  Future<void> _updateUserRole(
    String uid,
    String email,
    String currentRole,
    String newRole,
  ) async {
    if (uid == AuthService.instance.uid && newRole != UserRoles.owner) {
      AdminUi.snack(
        context,
        'Owner cannot demote their own highest-authority account.',
        isError: true,
      );
      return;
    }
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'role': newRole,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await AuditLogRepository.instance.log(
      action: 'CHANGE_USER_ROLE',
      targetType: 'user',
      targetId: uid,
      details: 'Changed $email role from $currentRole to $newRole',
    );
    if (mounted) {
      AdminUi.snack(
        context,
        'Updated $email to ${UserRoles.label(newRole)}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingRole) {
      return Scaffold(
        backgroundColor: AdminColors.cream,
        appBar: AdminUi.appBar('Roles & Permissions'),
        body: const Center(
          child: CircularProgressIndicator(color: AdminColors.blushPink),
        ),
      );
    }
    if (!_isOwner) {
      return Scaffold(
        backgroundColor: AdminColors.cream,
        appBar: AdminUi.appBar('Roles & Permissions'),
        body: AdminUi.emptyState(
          'Owner access is required to manage roles and permissions.',
          icon: Icons.lock_outline,
        ),
      );
    }
    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar('Roles & Permissions'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StreamBuilder<RolePermissionsConfig>(
            stream: SalonSettingsRepository.instance.streamPermissions(),
            builder: (context, snap) {
              final cfg = snap.data ?? const RolePermissionsConfig();
              Future<void> save(RolePermissionsConfig next) async {
                await SalonSettingsRepository.instance.savePermissions(next);
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AdminUi.sectionTitle('Owner Authority'),
                  AdminUi.card(
                    child: const Row(
                      children: [
                        Icon(Icons.shield_outlined, color: AdminColors.golden),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Owner has full, unrestricted authority over settings, permissions, finances, staff, and audit logs.',
                            style: TextStyle(
                              fontSize: 13,
                              color: AdminColors.mocha,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AdminUi.sectionTitle('Admin / Manager Permissions'),
                  AdminUi.card(
                    child: Column(
                      children: [
                        _permSwitch(
                          'Manage Appointments',
                          cfg.adminManageAppointments,
                          (v) => save(cfg.copyWith(adminManageAppointments: v)),
                        ),
                        _permSwitch(
                          'Manage Customers',
                          cfg.adminManageCustomers,
                          (v) => save(cfg.copyWith(adminManageCustomers: v)),
                        ),
                        _permSwitch(
                          'Manage Staff',
                          cfg.adminManageStaff,
                          (v) => save(cfg.copyWith(adminManageStaff: v)),
                        ),
                        _permSwitch(
                          'Manage Services & Categories',
                          cfg.adminManageServices,
                          (v) => save(cfg.copyWith(adminManageServices: v)),
                        ),
                        _permSwitch(
                          'Manage Packages & Memberships',
                          cfg.adminManagePackages,
                          (v) => save(cfg.copyWith(adminManagePackages: v)),
                        ),
                        _permSwitch(
                          'Manage Payments & Transactions',
                          cfg.adminManagePayments,
                          (v) => save(cfg.copyWith(adminManagePayments: v)),
                        ),
                        _permSwitch(
                          'Manage Refunds',
                          cfg.adminManageRefunds,
                          (v) => save(cfg.copyWith(adminManageRefunds: v)),
                        ),
                        _permSwitch(
                          'View Revenue Reports',
                          cfg.adminViewReports,
                          (v) => save(cfg.copyWith(adminViewReports: v)),
                        ),
                        _permSwitch(
                          'Manage Beauty Gallery',
                          cfg.adminManageGallery,
                          (v) => save(cfg.copyWith(adminManageGallery: v)),
                        ),
                        _permSwitch(
                          'Manage Offers & Discounts',
                          cfg.adminManageOffers,
                          (v) => save(cfg.copyWith(adminManageOffers: v)),
                        ),
                        _permSwitch(
                          'Send Notifications',
                          cfg.adminSendNotifications,
                          (v) => save(cfg.copyWith(adminSendNotifications: v)),
                        ),
                        _permSwitch(
                          'Manage Salon Settings',
                          cfg.adminManageSettings,
                          (v) => save(cfg.copyWith(adminManageSettings: v)),
                        ),
                      ],
                    ),
                  ),
                  AdminUi.sectionTitle('Staff / Beautician Permissions'),
                  AdminUi.card(
                    child: Column(
                      children: [
                        _permSwitch(
                          'Update Assigned Appointment Status',
                          cfg.staffUpdateAppointmentStatus,
                          (v) => save(
                            cfg.copyWith(staffUpdateAppointmentStatus: v),
                          ),
                        ),
                        _permSwitch(
                          'Manage Own Availability',
                          cfg.staffManageOwnAvailability,
                          (v) => save(
                            cfg.copyWith(staffManageOwnAvailability: v),
                          ),
                        ),
                        _permSwitch(
                          'View Customer Phone on Assigned Bookings',
                          cfg.staffViewCustomerPhone,
                          (v) => save(cfg.copyWith(staffViewCustomerPhone: v)),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          AdminUi.sectionTitle('Registered Accounts & Roles'),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting &&
                  !snap.hasData) {
                return const Center(
                  child: CircularProgressIndicator(color: AdminColors.blushPink),
                );
              }
              final docs = snap.data?.docs ?? const [];
              if (docs.isEmpty) {
                return AdminUi.emptyState('No registered user accounts');
              }
              return Column(
                children: docs.map((d) {
                  final data = d.data();
                  final name = (data['fullName'] as String?) ?? 'User';
                  final email = (data['email'] as String?) ?? '';
                  final role = AuthService.instance
                      .normalizeRole(data['role'] as String?);
                  return AdminUi.card(
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor:
                              AdminColors.blushPink.withValues(alpha: 0.2),
                          child: Text(
                            name.isEmpty ? '?' : name[0].toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AdminColors.mocha,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AdminColors.mocha,
                                ),
                              ),
                              Text(
                                email,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AdminColors.mocha
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                        DropdownButton<String>(
                          value: role,
                          underline: const SizedBox.shrink(),
                          items: const [
                            DropdownMenuItem(
                              value: UserRoles.owner,
                              child: Text('Owner'),
                            ),
                            DropdownMenuItem(
                              value: UserRoles.admin,
                              child: Text('Admin / Manager'),
                            ),
                            DropdownMenuItem(
                              value: UserRoles.staff,
                              child: Text('Staff / Beautician'),
                            ),
                            DropdownMenuItem(
                              value: UserRoles.customer,
                              child: Text('Customer'),
                            ),
                          ],
                          onChanged: (next) {
                            if (next != null && next != role) {
                              _updateUserRole(d.id, email, role, next);
                            }
                          },
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _permSwitch(String label, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(label, style: const TextStyle(color: AdminColors.mocha)),
      value: value,
      activeTrackColor: AdminColors.blushPink,
      onChanged: onChanged,
    );
  }
}
