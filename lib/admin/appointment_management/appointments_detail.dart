import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../models/staff_model.dart';
import '../../services/appointment_repository.dart';
import '../../services/auth_service.dart';
import '../../services/staff_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';

class AppointmentsDetailScreen extends StatefulWidget {
  final AppointmentModel appointment;
  final bool staffOnly;

  const AppointmentsDetailScreen({
    super.key,
    required this.appointment,
    this.staffOnly = false,
  });

  @override
  State<AppointmentsDetailScreen> createState() =>
      _AppointmentsDetailScreenState();
}

class _AppointmentsDetailScreenState extends State<AppointmentsDetailScreen> {
  Future<void> _setStatus(
    AppointmentModel a,
    String status, {
    bool ask = false,
  }) async {
    if (ask) {
      final ok = await AdminUi.confirm(
        context,
        title: '$status appointment?',
        message:
            'Mark ${a.customerName}\'s ${a.serviceName} appointment as $status?',
        confirmText: status == AppointmentStatus.cancelled
            ? 'Cancel appointment'
            : status,
        danger: status == AppointmentStatus.cancelled,
      );
      if (!ok) return;
    }
    final res = await AppointmentRepository.instance.updateAppointmentStatus(
      appointment: a,
      newStatus: status,
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? 'Appointment marked as $status'
          : (res.errorMessage ?? 'Could not update status'),
      isError: !res.success,
    );
  }

  Future<void> _reschedule(AppointmentModel a) async {
    final day = await AdminUi.pickDate(
      context,
      a.appointmentDate,
      first: HeerFormatters.today(),
    );
    if (day == null || !mounted) return;
    final time = await AdminUi.pickTime(context, a.appointmentTime);
    if (time == null || !mounted) return;

    final res = await AppointmentRepository.instance.updateAppointment(
      a.copyWith(appointmentDate: day, appointmentTime: time),
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? 'Appointment rescheduled'
          : (res.errorMessage ?? 'Could not reschedule'),
      isError: !res.success,
    );
  }

  Future<void> _editNotes(AppointmentModel a) async {
    final formKey = GlobalKey<FormState>();
    final c = TextEditingController(text: a.description);
    final ok = await AdminUi.formDialog(
      context,
      title: 'Appointment Notes',
      formKey: formKey,
      fields: (_) => AdminUi.field(
        c,
        'Notes',
        icon: Icons.notes,
        maxLines: 4,
        hint: 'Allergies, preferences...',
      ),
    );
    if (!ok) {
      c.dispose();
      return;
    }
    final res = await AppointmentRepository.instance.updateAppointmentFields(
      a.id,
      {'description': c.text.trim()},
    );
    c.dispose();
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? 'Notes updated'
          : (res.errorMessage ?? 'Could not update notes'),
      isError: !res.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final apptStream = widget.staffOnly
        ? AppointmentRepository.instance
            .streamStaffAppointments(staffUid: AuthService.instance.uid)
        : AppointmentRepository.instance.streamAllAppointments();
    return StreamBuilder<List<AppointmentModel>>(
      stream: apptStream,
      builder: (context, apptSnap) {
        final a = (apptSnap.data ?? const [])
                .where((x) => x.id == widget.appointment.id)
                .firstOrNull ??
            widget.appointment;

        return StreamBuilder<List<StaffMemberModel>>(
          stream: StaffRepository.instance.streamStaff(),
          builder: (context, staffSnap) {
            final allStaff = staffSnap.data ?? const [];
            final staffIds = ['', ...allStaff.map((s) => s.id)];
            final currentStaff = staffIds.contains(a.staffId) ? a.staffId : '';

            return Scaffold(
              backgroundColor: AdminColors.cream,
              appBar: AdminUi.appBar('Appointment Details'),
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: HeerImage(
                      a.image,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      fallbackIconSize: 48,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          a.serviceName,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AdminColors.mocha,
                          ),
                        ),
                      ),
                      AdminUi.statusChip(a.appointmentStatus),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AdminUi.card(
                    child: Column(
                      children: [
                        AdminUi.infoRow(
                          Icons.confirmation_number_outlined,
                          'Booking ID',
                          a.id,
                        ),
                        AdminUi.infoRow(
                          Icons.person_outline,
                          'Customer',
                          a.customerName,
                        ),
                        if (!widget.staffOnly && a.customerPhone.isNotEmpty)
                          AdminUi.infoRow(
                            Icons.phone_outlined,
                            'Phone',
                            a.customerPhone,
                          ),
                        AdminUi.infoRow(
                          Icons.calendar_today,
                          'Date',
                          HeerFormatters.longDate(a.appointmentDate),
                        ),
                        AdminUi.infoRow(
                          Icons.access_time,
                          'Time',
                          a.appointmentTime,
                        ),
                        if (!widget.staffOnly)
                          AdminUi.infoRow(
                            Icons.payments_outlined,
                            'Price',
                            '${HeerFormatters.formatPrice(a.price)} (${a.paymentStatus})',
                          ),
                        AdminUi.infoRow(
                          Icons.badge_outlined,
                          'Beautician',
                          a.staffName.isEmpty ? 'Unassigned' : a.staffName,
                        ),
                        AdminUi.infoRow(Icons.notes, 'Notes', a.description),
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerRight,
                          child: AdminUi.smallButton(
                            'Edit notes',
                            () => _editNotes(a),
                            outlined: true,
                            color: AdminColors.mocha,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!widget.staffOnly) ...[
                    AdminUi.sectionTitle('Assign Staff'),
                    AdminUi.dropdown<String>(
                      value: currentStaff,
                      items: staffIds,
                      label: 'Beautician',
                      icon: Icons.badge_outlined,
                      itemLabel: (id) {
                        if (id.isEmpty) return 'Unassigned';
                        final s = allStaff.firstWhere((e) => e.id == id);
                        return s.active ? s.name : '${s.name} (inactive)';
                      },
                      onChanged: (id) async {
                        if (id == null) return;
                        final staff = id.isEmpty
                            ? null
                            : allStaff.where((s) => s.id == id).firstOrNull;
                        final res = await AppointmentRepository.instance
                            .assignStaff(appointment: a, staff: staff);
                        if (!context.mounted) return;
                        AdminUi.snack(
                          context,
                          res.success
                              ? (staff == null
                                  ? 'Staff unassigned'
                                  : 'Assigned to ${staff.name}')
                              : (res.errorMessage ?? 'Could not assign staff'),
                          isError: !res.success,
                        );
                      },
                    ),
                  ],
                  AdminUi.sectionTitle('Actions'),
                  if (a.appointmentStatus == AppointmentStatus.pending) ...[
                    AdminUi.primaryButton(
                      'CONFIRM APPOINTMENT',
                      () => _setStatus(a, AppointmentStatus.upcoming),
                      icon: Icons.check_circle_outline,
                      color: AdminColors.green,
                    ),
                    if (!widget.staffOnly) ...[
                      const SizedBox(height: 10),
                      AdminUi.primaryButton(
                        'REJECT / CANCEL',
                        () => _setStatus(
                          a,
                          AppointmentStatus.cancelled,
                          ask: true,
                        ),
                        icon: Icons.cancel_outlined,
                        color: AdminColors.red,
                      ),
                    ],
                  ],
                  if (a.appointmentStatus == AppointmentStatus.upcoming) ...[
                    AdminUi.primaryButton(
                      'MARK AS COMPLETED',
                      () => _setStatus(
                        a,
                        AppointmentStatus.completed,
                        ask: true,
                      ),
                      icon: Icons.done_all,
                      color: AdminColors.green,
                    ),
                    if (!widget.staffOnly) ...[
                      const SizedBox(height: 10),
                      AdminUi.primaryButton(
                        'RESCHEDULE',
                        () => _reschedule(a),
                        icon: Icons.edit_calendar,
                      ),
                      const SizedBox(height: 10),
                      AdminUi.primaryButton(
                        'CANCEL APPOINTMENT',
                        () => _setStatus(
                          a,
                          AppointmentStatus.cancelled,
                          ask: true,
                        ),
                        icon: Icons.cancel_outlined,
                        color: AdminColors.red,
                      ),
                    ],
                  ],
                  if (a.appointmentStatus == AppointmentStatus.cancelled &&
                      !widget.staffOnly)
                    AdminUi.primaryButton(
                      'RESTORE APPOINTMENT',
                      () => _setStatus(a, AppointmentStatus.upcoming),
                      icon: Icons.restore,
                    ),
                  if (a.appointmentStatus == AppointmentStatus.completed)
                    AdminUi.card(
                      child: const Row(
                        children: [
                          Icon(Icons.verified, color: AdminColors.green),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'This appointment has been completed.',
                              style: TextStyle(color: AdminColors.mocha),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
