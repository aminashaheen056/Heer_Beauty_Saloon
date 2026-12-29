import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../services/appointment_repository.dart';
import '../../services/auth_service.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';
import 'appointments_detail.dart';

class AllAppointmentsScreen extends StatefulWidget {
  final bool staffOnly;

  const AllAppointmentsScreen({super.key, this.staffOnly = false});

  @override
  State<AllAppointmentsScreen> createState() => _AllAppointmentsScreenState();
}

class _AllAppointmentsScreenState extends State<AllAppointmentsScreen> {
  static const filters = [
    'All',
    'Today',
    AppointmentStatus.pending,
    AppointmentStatus.upcoming,
    AppointmentStatus.completed,
    AppointmentStatus.cancelled,
  ];

  String _filter = 'All';
  String _query = '';
  DateTime? _selectedDate;

  Future<void> _updateStatus(AppointmentModel item, String newStatus) async {
    final res = await AppointmentRepository.instance.updateAppointmentStatus(
      appointment: item,
      newStatus: newStatus,
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? 'Updated status to $newStatus'
          : (res.errorMessage ?? 'Could not update status'),
      isError: !res.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.uid;
    final stream = widget.staffOnly
        ? AppointmentRepository.instance.streamStaffAppointments(staffUid: uid)
        : AppointmentRepository.instance.streamAllAppointments();

    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar(
        widget.staffOnly ? 'My Assigned Appointments' : 'All Appointments',
        actions: [
          IconButton(
            tooltip: _selectedDate == null ? 'Filter by date' : 'Clear date',
            icon: Icon(
              _selectedDate == null
                  ? Icons.calendar_today_outlined
                  : Icons.event_busy,
            ),
            onPressed: () async {
              if (_selectedDate != null) {
                setState(() => _selectedDate = null);
                return;
              }
              final picked = await AdminUi.pickDate(context, DateTime.now());
              if (picked != null) setState(() => _selectedDate = picked);
            },
          ),
        ],
      ),
      body: StreamBuilder<List<AppointmentModel>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AdminColors.blushPink),
            );
          }

          if (snapshot.hasError) {
            return AdminUi.emptyState(
              'Could not load appointments. Check connection or permissions.',
              icon: Icons.cloud_off,
            );
          }

          final all = snapshot.data ?? [];
          final todayKey = HeerFormatters.dateKey(DateTime.now());
          final list = all.where((a) {
            final matchesFilter = _filter == 'All' ||
                (_filter == 'Today' && a.dateKey == todayKey) ||
                a.appointmentStatus == _filter;
            final matchesDate = _selectedDate == null ||
                a.dateKey == HeerFormatters.dateKey(_selectedDate!);
            final q = _query.toLowerCase();
            final matchesQuery = q.isEmpty ||
                a.customerName.toLowerCase().contains(q) ||
                a.serviceName.toLowerCase().contains(q) ||
                a.serviceCategory.toLowerCase().contains(q) ||
                a.staffName.toLowerCase().contains(q);
            return matchesFilter && matchesDate && matchesQuery;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Column(
                  children: [
                    AdminUi.searchBar(
                      'Search customer, service, category, or staff',
                      (v) => setState(() => _query = v),
                    ),
                    const SizedBox(height: 10),
                    AdminUi.filterChips(
                      filters.map((f) {
                        if (f == 'All') return 'All (${all.length})';
                        if (f == 'Today') {
                          final c =
                              all.where((a) => a.dateKey == todayKey).length;
                          return 'Today ($c)';
                        }
                        return '$f (${all.where((a) => a.appointmentStatus == f).length})';
                      }).toList(),
                      _filter == 'All'
                          ? 'All (${all.length})'
                          : _filter == 'Today'
                              ? 'Today (${all.where((a) => a.dateKey == todayKey).length})'
                              : '$_filter (${all.where((a) => a.appointmentStatus == _filter).length})',
                      (label) =>
                          setState(() => _filter = label.split(' ').first),
                    ),
                    if (_selectedDate != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Chip(
                            label: Text(
                              'Date: ${HeerFormatters.longDate(_selectedDate!)}',
                            ),
                            onDeleted: () =>
                                setState(() => _selectedDate = null),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? AdminUi.emptyState(
                        'No appointments available',
                        icon: Icons.event_busy,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final a = list[i];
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
                            child: Row(
                              children: [
                                AdminUi.thumb(a.image, size: 58),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              a.serviceName,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: AdminColors.mocha,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                          AdminUi.statusChip(
                                            a.appointmentStatus,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${a.customerName} • ${a.serviceCategory}',
                                        style: const TextStyle(
                                          color: AdminColors.mocha,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        widget.staffOnly
                                            ? '${a.dateKey} • ${a.appointmentTime}'
                                            : '${a.dateKey} • ${a.appointmentTime} • ${HeerFormatters.formatPrice(a.price)} (${a.paymentStatus})',
                                        style: TextStyle(
                                          color: AdminColors.mocha
                                              .withValues(alpha: 0.7),
                                          fontSize: 12,
                                        ),
                                      ),
                                      if (a.staffName.isNotEmpty)
                                        Text(
                                          'Beautician: ${a.staffName}',
                                          style: const TextStyle(
                                            color: AdminColors.golden,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  icon: const Icon(
                                    Icons.more_vert,
                                    color: AdminColors.mocha,
                                  ),
                                  onSelected: (value) =>
                                      _updateStatus(a, value),
                                  itemBuilder: (_) => AppointmentStatus.all
                                      .map(
                                        (s) => PopupMenuItem(
                                          value: s,
                                          child: Text('Mark $s'),
                                        ),
                                      )
                                      .toList(),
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
