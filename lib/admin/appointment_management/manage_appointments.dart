import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../models/customer_model.dart';
import '../../models/service_models.dart';
import '../../models/staff_model.dart';
import '../../services/appointment_repository.dart';
import '../../services/auth_service.dart';
import '../../services/customer_repository.dart';
import '../../services/service_repository.dart';
import '../../services/staff_repository.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';
import 'appointments_detail.dart';

/// Live schedule manager for Pending, Upcoming, and Today's appointments.
class ManageAppointmentsScreen extends StatefulWidget {
  final bool staffOnly;

  const ManageAppointmentsScreen({super.key, this.staffOnly = false});

  @override
  State<ManageAppointmentsScreen> createState() =>
      _ManageAppointmentsScreenState();
}

class _ManageAppointmentsScreenState extends State<ManageAppointmentsScreen> {
  List<AppointmentModel> _sorted(Iterable<AppointmentModel> items) {
    final list = items.toList();
    list.sort((a, b) {
      final d = a.appointmentDate.compareTo(b.appointmentDate);
      return d != 0
          ? d
          : HeerFormatters.minutesFromString(a.appointmentTime)
              .compareTo(HeerFormatters.minutesFromString(b.appointmentTime));
    });
    return list;
  }

  Future<void> _changeStatus(AppointmentModel a, String status) async {
    if (status == AppointmentStatus.cancelled) {
      final ok = await AdminUi.confirm(
        context,
        title: 'Cancel appointment?',
        message:
            '${a.customerName}\'s ${a.serviceName} appointment will be cancelled.',
        confirmText: 'Cancel appointment',
        danger: true,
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
          ? 'Marked as $status'
          : (res.errorMessage ?? 'Could not update status'),
      isError: !res.success,
    );
  }

  Future<void> _assignStaff(
    AppointmentModel a,
    List<StaffMemberModel> activeStaff,
  ) async {
    if (activeStaff.isEmpty) {
      AdminUi.snack(
        context,
        'No active staff members added yet.',
        isError: true,
      );
      return;
    }

    final eligible = activeStaff
        .where((s) => s.canPerformService(
              serviceId: a.serviceId,
            ))
        .toList();
    final options = eligible.isEmpty ? activeStaff : eligible;

    final pickedId = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: AdminColors.cream,
        title: const Text(
          'Assign Beautician',
          style: TextStyle(
            color: AdminColors.mocha,
            fontWeight: FontWeight.bold,
          ),
        ),
        children: [
          ...options.map(
            (s) => SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, s.id),
              child: Row(
                children: [
                  const Icon(
                    Icons.badge_outlined,
                    color: AdminColors.golden,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${s.name} • ${s.specialization} (${s.onDuty ? 'Available' : 'Off duty'})',
                      style: const TextStyle(color: AdminColors.mocha),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, ''),
            child: const Text(
              'Unassign',
              style: TextStyle(color: AdminColors.red),
            ),
          ),
        ],
      ),
    );
    if (pickedId == null) return;
    final staff = pickedId.isEmpty
        ? null
        : options.where((s) => s.id == pickedId).firstOrNull;
    final res = await AppointmentRepository.instance.assignStaff(
      appointment: a,
      staff: staff,
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? (staff == null ? 'Staff unassigned' : 'Assigned to ${staff.name}')
          : (res.errorMessage ?? 'Could not assign staff'),
      isError: !res.success,
    );
  }

  Future<void> _addWalkIn(
    List<CustomerModel> customers,
    List<ServiceItemModel> services,
    List<StaffMemberModel> activeStaff,
  ) async {
    final activeCustomers = customers.where((c) => !c.blocked).toList();
    final activeServices =
        services.where((s) => s.active && s.available).toList();
    if (activeCustomers.isEmpty || activeServices.isEmpty) {
      AdminUi.snack(
        context,
        'Need at least one registered customer and one active service.',
        isError: true,
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    CustomerModel customer = activeCustomers.first;
    ServiceItemModel service = activeServices.first;
    String staffId = '';
    DateTime day = HeerFormatters.today();
    String time = '10:00 AM';
    final staffIds = ['', ...activeStaff.map((s) => s.id)];

    final ok = await AdminUi.formDialog(
      context,
      title: 'New Appointment',
      formKey: formKey,
      confirmText: 'Book',
      fields: (setState) => Column(
        children: [
          AdminUi.dropdown<CustomerModel>(
            value: customer,
            items: activeCustomers,
            label: 'Customer',
            icon: Icons.person_outline,
            itemLabel: (c) => '${c.fullName} (${c.email})',
            onChanged: (v) => setState(() => customer = v ?? customer),
          ),
          AdminUi.dropdown<ServiceItemModel>(
            value: service,
            items: activeServices,
            label: 'Service',
            icon: Icons.spa_outlined,
            itemLabel: (s) =>
                '${s.name} (${HeerFormatters.formatPrice(s.price)})',
            onChanged: (v) => setState(() => service = v ?? service),
          ),
          AdminUi.dropdown<String>(
            value: staffId,
            items: staffIds,
            label: 'Beautician',
            icon: Icons.badge_outlined,
            itemLabel: (id) => id.isEmpty
                ? 'Unassigned'
                : activeStaff.firstWhere((s) => s.id == id).name,
            onChanged: (v) => setState(() => staffId = v ?? ''),
          ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final d = await AdminUi.pickDate(
                      context,
                      day,
                      first: HeerFormatters.today(),
                    );
                    if (d != null) setState(() => day = d);
                  },
                  icon: const Icon(Icons.calendar_today, size: 16),
                  label: Text(HeerFormatters.dayMonth(day)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AdminColors.mocha,
                    side: const BorderSide(color: AdminColors.golden),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final t = await AdminUi.pickTime(context, time);
                    if (t != null) setState(() => time = t);
                  },
                  icon: const Icon(Icons.access_time, size: 16),
                  label: Text(time),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AdminColors.mocha,
                    side: const BorderSide(color: AdminColors.golden),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (!ok) return;
    final staff = staffId.isEmpty
        ? null
        : activeStaff.where((s) => s.id == staffId).firstOrNull;
    final res = await AppointmentRepository.instance.createAppointment(
      AppointmentModel(
        id: '',
        userId: customer.uid,
        customerName: customer.fullName,
        customerEmail: customer.email,
        customerPhone: customer.phone,
        serviceId: service.id,
        serviceName: service.name,
        serviceCategory: service.categoryName,
        serviceSubcategory: service.subcategoryName,
        durationMinutes: service.durationMinutes,
        price: service.price.toDouble(),
        appointmentDate: day,
        appointmentTime: time,
        appointmentStatus: AppointmentStatus.upcoming,
        paymentStatus: PaymentStatus.pending,
        paymentMethod: 'Cash at Salon',
        isConfirmed: true,
        staffId: staff?.id ?? '',
        staffUid: staff?.uid ?? '',
        staffName: staff?.name ?? '',
        image: service.imageUrl,
      ),
      isAdminWalkIn: true,
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? 'Appointment booked for ${customer.fullName}'
          : (res.errorMessage ?? 'Could not create appointment'),
      isError: !res.success,
    );
  }

  Widget _card(AppointmentModel a, List<StaffMemberModel> activeStaff) {
    final actions = <Widget>[];
    if (a.appointmentStatus == AppointmentStatus.pending) {
      actions.addAll([
        AdminUi.smallButton(
          'Confirm',
          () => _changeStatus(a, AppointmentStatus.upcoming),
          color: AdminColors.green,
        ),
        if (!widget.staffOnly)
          AdminUi.smallButton(
            'Reject',
            () => _changeStatus(a, AppointmentStatus.cancelled),
            color: AdminColors.red,
            outlined: true,
          ),
      ]);
    } else if (a.appointmentStatus == AppointmentStatus.upcoming) {
      actions.addAll([
        AdminUi.smallButton(
          'Complete',
          () => _changeStatus(a, AppointmentStatus.completed),
          color: AdminColors.green,
        ),
        if (!widget.staffOnly)
          AdminUi.smallButton(
            'Cancel',
            () => _changeStatus(a, AppointmentStatus.cancelled),
            color: AdminColors.red,
            outlined: true,
          ),
      ]);
    }
    if (!widget.staffOnly) {
      actions.add(
        AdminUi.smallButton(
          'Assign',
          () => _assignStaff(a, activeStaff),
          outlined: true,
          color: AdminColors.mocha,
        ),
      );
    }

    return AdminUi.card(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AppointmentsDetailScreen(
            appointment: a,
            staffOnly: widget.staffOnly,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AdminUi.thumb(a.image, size: 54),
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
                      a.customerName,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AdminColors.mocha,
                      ),
                    ),
                    Text(
                      '${HeerFormatters.dayMonth(a.appointmentDate)}  •  ${a.appointmentTime}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AdminColors.mocha.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
              AdminUi.statusChip(a.appointmentStatus),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.badge_outlined,
                size: 15,
                color: a.staffName.isEmpty
                    ? AdminColors.orange
                    : AdminColors.golden,
              ),
              const SizedBox(width: 6),
              Text(
                a.staffName.isEmpty ? 'No staff assigned' : a.staffName,
                style: TextStyle(
                  fontSize: 12.5,
                  color: a.staffName.isEmpty
                      ? AdminColors.orange
                      : AdminColors.mocha,
                ),
              ),
              const Spacer(),
              if (!widget.staffOnly)
                Text(
                  HeerFormatters.formatPrice(a.price),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AdminColors.mocha,
                  ),
                ),
            ],
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 6, children: actions),
          ],
        ],
      ),
    );
  }

  Widget _tab(
    List<AppointmentModel> items,
    String emptyText,
    List<StaffMemberModel> activeStaff,
  ) {
    if (items.isEmpty) {
      return AdminUi.emptyState(emptyText, icon: Icons.event_available);
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      itemCount: items.length,
      itemBuilder: (context, i) => _card(items[i], activeStaff),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.uid;
    final apptStream = widget.staffOnly
        ? AppointmentRepository.instance.streamStaffAppointments(staffUid: uid)
        : AppointmentRepository.instance.streamAllAppointments();

    return StreamBuilder<List<AppointmentModel>>(
      stream: apptStream,
      builder: (context, apptSnap) {
        final all = apptSnap.data ?? const [];
        final today = HeerFormatters.today();
        final pending = _sorted(
          all.where((a) => a.appointmentStatus == AppointmentStatus.pending),
        );
        final upcoming = _sorted(
          all.where((a) => a.appointmentStatus == AppointmentStatus.upcoming),
        );
        final todays = _sorted(
          all.where((a) =>
              HeerFormatters.sameDay(a.appointmentDate, today) &&
              a.appointmentStatus != AppointmentStatus.cancelled),
        );

        return StreamBuilder<List<StaffMemberModel>>(
          stream: StaffRepository.instance.streamStaff(activeOnly: true),
          builder: (context, staffSnap) {
            final activeStaff = staffSnap.data ?? const [];
            return DefaultTabController(
              length: 3,
              child: Scaffold(
                backgroundColor: AdminColors.cream,
                appBar: AdminUi.appBar(
                  widget.staffOnly ? 'My Schedule' : 'Manage Appointments',
                  bottom: TabBar(
                    labelColor: AdminColors.blushPink,
                    unselectedLabelColor: AdminColors.mocha,
                    indicatorColor: AdminColors.blushPink,
                    tabs: [
                      Tab(text: 'Pending (${pending.length})'),
                      Tab(text: 'Upcoming (${upcoming.length})'),
                      Tab(text: 'Today (${todays.length})'),
                    ],
                  ),
                ),
                floatingActionButton: widget.staffOnly
                    ? null
                    : StreamBuilder<List<CustomerModel>>(
                        stream: CustomerRepository.instance.streamCustomers(),
                        builder: (context, custSnap) =>
                            StreamBuilder<List<ServiceItemModel>>(
                          stream: ServiceRepository.instance
                              .streamServices(activeOnly: true),
                          builder: (context, svcSnap) => AdminUi.fab(
                            'New Booking',
                            Icons.add,
                            () => _addWalkIn(
                              custSnap.data ?? const [],
                              svcSnap.data ?? const [],
                              activeStaff,
                            ),
                          ),
                        ),
                      ),
                body: (apptSnap.connectionState == ConnectionState.waiting &&
                        !apptSnap.hasData)
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AdminColors.blushPink,
                        ),
                      )
                    : TabBarView(
                        children: [
                          _tab(
                            pending,
                            'No appointments waiting for approval',
                            activeStaff,
                          ),
                          _tab(
                            upcoming,
                            'No upcoming appointments',
                            activeStaff,
                          ),
                          _tab(
                            todays,
                            'Nothing scheduled for today',
                            activeStaff,
                          ),
                        ],
                      ),
              ),
            );
          },
        );
      },
    );
  }
}
