import 'package:flutter/material.dart';

import '../../models/staff_model.dart';
import '../../services/auth_service.dart';
import '../../services/staff_repository.dart';
import '../../theme/heer_theme.dart';
import '../admin_store.dart';
import '../admin_theme.dart';

/// Lists active staff members (or only the current Staff user when [selfOnly] is true)
/// with Firestore-backed editable working days, hours and duty status.
class ManageStaffAvailabilityScreen extends StatefulWidget {
  final StaffMemberModel? staff;
  final bool selfOnly;

  const ManageStaffAvailabilityScreen({
    super.key,
    this.staff,
    this.selfOnly = false,
  });

  @override
  State<ManageStaffAvailabilityScreen> createState() =>
      _ManageStaffAvailabilityScreenState();
}

class _ManageStaffAvailabilityScreenState
    extends State<ManageStaffAvailabilityScreen> {
  Future<void> _pickTime(StaffMemberModel s, bool start) async {
    final picked = await AdminUi.pickTime(
      context,
      start ? s.startTime : s.endTime,
    );
    if (picked == null) return;
    await StaffRepository.instance.updateAvailability(
      staffId: s.id,
      startTime: start ? picked : null,
      endTime: start ? null : picked,
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.uid;

    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar(
        widget.selfOnly ? 'My Availability' : 'Staff Availability',
      ),
      body: StreamBuilder<List<StaffMemberModel>>(
        stream: StaffRepository.instance.streamStaff(activeOnly: true),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting &&
              !snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AdminColors.blushPink),
            );
          }

          var list = snap.data ?? const [];
          if (widget.selfOnly) {
            list = list
                .where((s) => s.uid == uid || s.id == uid)
                .toList();
          }

          if (list.isEmpty) {
            return AdminUi.emptyState(
              widget.selfOnly
                  ? 'No staff profile linked to your account yet.'
                  : 'No active staff members added yet.',
              icon: Icons.schedule,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final s = list[i];
              return AdminUi.card(
                padding: EdgeInsets.zero,
                child: Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    key: PageStorageKey(s.id),
                    initiallyExpanded:
                        widget.staff?.id == s.id || widget.selfOnly,
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    childrenPadding:
                        const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    leading: ClipOval(
                      child: HeerImage(
                        s.imageUrl,
                        width: 46,
                        height: 46,
                        fit: BoxFit.cover,
                        fallbackIcon: Icons.person,
                        fallbackIconSize: 24,
                      ),
                    ),
                    title: Text(
                      s.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AdminColors.mocha,
                      ),
                    ),
                    subtitle: Text(
                      '${s.workingDays.length} days  •  ${s.startTime} - ${s.endTime}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AdminColors.mocha.withValues(alpha: 0.75),
                      ),
                    ),
                    trailing: AdminUi.statusChip(
                      s.onDuty ? 'Available' : 'Off duty',
                    ),
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Available for bookings',
                          style: TextStyle(color: AdminColors.mocha),
                        ),
                        value: s.onDuty,
                        activeTrackColor: AdminColors.blushPink,
                        onChanged: (v) => StaffRepository.instance
                            .updateAvailability(staffId: s.id, onDuty: v),
                      ),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Working days',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AdminColors.mocha,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: AdminStore.weekDays.map((d) {
                          final on = s.workingDays.contains(d);
                          return FilterChip(
                            label: Text(d),
                            selected: on,
                            showCheckmark: false,
                            selectedColor: AdminColors.blushPink,
                            backgroundColor: Colors.white,
                            side: const BorderSide(
                              color: AdminColors.softBeige,
                            ),
                            labelStyle: TextStyle(
                              color: on ? Colors.white : AdminColors.mocha,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (v) {
                              final next = Set<String>.from(s.workingDays);
                              if (v) {
                                next.add(d);
                              } else {
                                next.remove(d);
                              }
                              StaffRepository.instance.updateAvailability(
                                staffId: s.id,
                                workingDays: AdminStore.weekDays
                                    .where(next.contains)
                                    .toList(),
                              );
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickTime(s, true),
                              icon: const Icon(Icons.login, size: 16),
                              label: Text('Start ${s.startTime}'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AdminColors.mocha,
                                side: const BorderSide(
                                  color: AdminColors.golden,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickTime(s, false),
                              icon: const Icon(Icons.logout, size: 16),
                              label: Text('End ${s.endTime}'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AdminColors.mocha,
                                side: const BorderSide(
                                  color: AdminColors.golden,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
