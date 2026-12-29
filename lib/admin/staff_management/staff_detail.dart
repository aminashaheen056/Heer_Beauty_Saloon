import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../models/staff_model.dart';
import '../../services/appointment_repository.dart';
import '../../services/auth_service.dart';
import '../../services/staff_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';
import '../admin_store.dart';
import '../admin_theme.dart';
import '../appointment_management/appointments_detail.dart';
import 'add_staff.dart';
import 'manage_staff_availability.dart';

class StaffDetailScreen extends StatefulWidget {
  final StaffMemberModel staff;

  const StaffDetailScreen({super.key, required this.staff});

  @override
  State<StaffDetailScreen> createState() => _StaffDetailScreenState();
}

class _StaffDetailScreenState extends State<StaffDetailScreen> {
  Future<void> _toggleActive(StaffMemberModel s) async {
    final deactivating = s.active;
    final ok = await AdminUi.confirm(
      context,
      title: deactivating ? 'Deactivate staff?' : 'Activate staff?',
      message: deactivating
          ? '${s.name} will no longer be available for new appointments.'
          : '${s.name} will be available for appointments again.',
      confirmText: deactivating ? 'Deactivate' : 'Activate',
      danger: deactivating,
    );
    if (!ok) return;
    await StaffRepository.instance.updateAvailability(
      staffId: s.id,
      active: !s.active,
    );
  }

  Future<void> _delete(
    StaffMemberModel s,
    List<AppointmentModel> assigned,
  ) async {
    final openCount = assigned
        .where((a) =>
            a.appointmentStatus == AppointmentStatus.pending ||
            a.appointmentStatus == AppointmentStatus.upcoming)
        .length;
    final ok = await AdminUi.confirm(
      context,
      title: 'Delete staff member?',
      message: openCount > 0
          ? '${s.name} still has $openCount open appointment(s). They will become unassigned.'
          : '${s.name} will be removed permanently.',
      confirmText: 'Delete',
      danger: true,
    );
    if (!ok) return;
    final res = await StaffRepository.instance.deleteStaff(s);
    if (!mounted) return;
    if (res.success) {
      Navigator.pop(context);
    } else {
      AdminUi.snack(
        context,
        res.errorMessage ?? 'Could not delete staff member',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<StaffMemberModel>>(
      stream: StaffRepository.instance.streamStaff(),
      builder: (context, staffSnap) {
        final s = (staffSnap.data ?? const [])
                .where((item) => item.id == widget.staff.id)
                .firstOrNull ??
            widget.staff;

        return StreamBuilder<List<AppointmentModel>>(
          stream: AppointmentRepository.instance.streamAllAppointments(),
          builder: (context, apptSnap) {
            final appts = (apptSnap.data ?? const [])
                .where((a) => a.staffId == s.id)
                .toList()
              ..sort((a, b) => b.appointmentDate.compareTo(a.appointmentDate));
            final completed = appts
                .where((a) => a.appointmentStatus == AppointmentStatus.completed)
                .length;
            final open = appts
                .where((a) =>
                    a.appointmentStatus == AppointmentStatus.pending ||
                    a.appointmentStatus == AppointmentStatus.upcoming)
                .toList();
            final earned = appts
                .where((a) => a.appointmentStatus == AppointmentStatus.completed)
                .fold<int>(0, (sum, a) => sum + a.price.round());

            return Scaffold(
              backgroundColor: AdminColors.cream,
              appBar: AdminUi.appBar(
                'Staff Details',
                actions: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddStaffScreen(staff: s),
                      ),
                    ),
                  ),
                ],
              ),
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Center(
                    child: ClipOval(
                      child: HeerImage(
                        s.imageUrl,
                        width: 110,
                        height: 110,
                        fit: BoxFit.cover,
                        fallbackIcon: Icons.person,
                        fallbackIconSize: 48,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    s.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AdminColors.mocha,
                    ),
                  ),
                  Text(
                    '${UserRoles.label(s.role)} • ${s.specialization}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AdminColors.golden,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AdminUi.statusChip(s.active ? 'Active' : 'Inactive'),
                      const SizedBox(width: 8),
                      if (s.active)
                        AdminUi.statusChip(
                          s.onDuty ? 'Available' : 'Off duty',
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AdminUi.statRow(
                    AdminUi.statCard(
                      icon: Icons.done_all,
                      label: 'Completed jobs',
                      value: '$completed',
                      color: AdminColors.green,
                    ),
                    AdminUi.statCard(
                      icon: Icons.payments_outlined,
                      label: 'Service value',
                      value: HeerFormatters.formatPrice(earned),
                      color: AdminColors.blue,
                    ),
                  ),
                  AdminUi.card(
                    child: Column(
                      children: [
                        AdminUi.infoRow(
                          Icons.timeline,
                          'Experience',
                          s.experience,
                        ),
                        AdminUi.infoRow(Icons.phone_outlined, 'Phone', s.phone),
                        AdminUi.infoRow(Icons.email_outlined, 'Email', s.email),
                        AdminUi.infoRow(
                          Icons.calendar_view_week,
                          'Works',
                          AdminStore.weekDays
                              .where(s.workingDays.contains)
                              .join(', '),
                        ),
                        AdminUi.infoRow(
                          Icons.access_time,
                          'Hours',
                          '${s.startTime} - ${s.endTime}',
                        ),
                      ],
                    ),
                  ),
                  if (s.description.isNotEmpty)
                    AdminUi.card(
                      child: Text(
                        s.description,
                        style: const TextStyle(
                          height: 1.5,
                          color: AdminColors.mocha,
                        ),
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: AdminUi.primaryButton(
                          'AVAILABILITY',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ManageStaffAvailabilityScreen(staff: s),
                            ),
                          ),
                          icon: Icons.schedule,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AdminUi.primaryButton(
                          s.active ? 'DEACTIVATE' : 'ACTIVATE',
                          () => _toggleActive(s),
                          icon: s.active
                              ? Icons.pause_circle_outline
                              : Icons.play_circle_outline,
                          color: s.active
                              ? AdminColors.orange
                              : AdminColors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  AdminUi.primaryButton(
                    'DELETE STAFF MEMBER',
                    () => _delete(s, appts),
                    icon: Icons.delete_outline,
                    color: AdminColors.red,
                  ),
                  AdminUi.sectionTitle('Open Assignments'),
                  if (open.isEmpty)
                    AdminUi.card(
                      child: const Text(
                        'No open appointments assigned',
                        style: TextStyle(color: AdminColors.mocha),
                      ),
                    )
                  else
                    ...open.map(
                      (a) => AdminUi.card(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AppointmentsDetailScreen(appointment: a),
                          ),
                        ),
                        child: Row(
                          children: [
                            AdminUi.thumb(a.image, size: 46),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    a.serviceName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AdminColors.mocha,
                                    ),
                                  ),
                                  Text(
                                    '${a.customerName}  •  ${HeerFormatters.dayMonth(a.appointmentDate)}, ${a.appointmentTime}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AdminColors.mocha
                                          .withValues(alpha: 0.75),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AdminUi.statusChip(a.appointmentStatus),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
