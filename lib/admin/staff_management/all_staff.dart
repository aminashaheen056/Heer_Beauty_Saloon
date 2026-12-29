import 'package:flutter/material.dart';

import '../../models/staff_model.dart';
import '../../services/auth_service.dart';
import '../../services/staff_repository.dart';
import '../../theme/heer_theme.dart';
import '../admin_theme.dart';
import 'add_staff.dart';
import 'staff_detail.dart';

class AllStaffScreen extends StatefulWidget {
  const AllStaffScreen({super.key});

  @override
  State<AllStaffScreen> createState() => _AllStaffScreenState();
}

class _AllStaffScreenState extends State<AllStaffScreen> {
  String _query = '';
  String _filter = 'All';

  Future<void> _add() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddStaffScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar('Staff Management'),
      floatingActionButton:
          AdminUi.fab('Add Staff', Icons.person_add_alt_1, _add),
      body: StreamBuilder<List<StaffMemberModel>>(
        stream: StaffRepository.instance.streamStaff(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting &&
              !snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AdminColors.blushPink),
            );
          }

          final all = snap.data ?? const [];
          final q = _query.toLowerCase();
          final list = all.where((s) {
            final matchesFilter = _filter == 'All' ||
                (_filter == 'Active' && s.active) ||
                (_filter == 'Inactive' && !s.active);
            final matchesQuery = q.isEmpty ||
                s.name.toLowerCase().contains(q) ||
                s.specialization.toLowerCase().contains(q) ||
                UserRoles.label(s.role).toLowerCase().contains(q);
            return matchesFilter && matchesQuery;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Column(
                  children: [
                    AdminUi.searchBar(
                      'Search name, role, or specialization',
                      (v) => setState(() => _query = v),
                    ),
                    const SizedBox(height: 10),
                    AdminUi.filterChips(
                      const ['All', 'Active', 'Inactive'],
                      _filter,
                      (v) => setState(() => _filter = v),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? AdminUi.emptyState(
                        all.isEmpty
                            ? 'No staff members added yet.'
                            : 'No staff members match your filter.',
                        icon: Icons.badge_outlined,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 90),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final s = list[i];
                          return AdminUi.card(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => StaffDetailScreen(staff: s),
                              ),
                            ),
                            child: Row(
                              children: [
                                Opacity(
                                  opacity: s.active ? 1 : 0.5,
                                  child: ClipOval(
                                    child: HeerImage(
                                      s.imageUrl,
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      fallbackIcon: Icons.person,
                                      fallbackIconSize: 30,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: AdminColors.mocha,
                                        ),
                                      ),
                                      Text(
                                        '${UserRoles.label(s.role)} • ${s.specialization}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AdminColors.golden,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        s.experience.isEmpty
                                            ? s.email
                                            : s.experience,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AdminColors.mocha
                                              .withValues(alpha: 0.7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    AdminUi.statusChip(
                                      s.active ? 'Active' : 'Inactive',
                                    ),
                                    const SizedBox(height: 6),
                                    if (s.active)
                                      AdminUi.statusChip(
                                        s.onDuty ? 'Available' : 'Off duty',
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
