import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../models/customer_model.dart';
import '../../services/appointment_repository.dart';
import '../../services/customer_repository.dart';
import '../admin_theme.dart';
import 'customers_detail.dart';

/// Displays only actual registered customers from Firestore (`users` where `role == 'customer'`).
class AllCustomersScreen extends StatefulWidget {
  const AllCustomersScreen({super.key});

  @override
  State<AllCustomersScreen> createState() => _AllCustomersScreenState();
}

class _AllCustomersScreenState extends State<AllCustomersScreen> {
  String _query = '';
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar('Customers'),
      body: StreamBuilder<List<CustomerModel>>(
        stream: CustomerRepository.instance.streamCustomers(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting &&
              !snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AdminColors.blushPink),
            );
          }
          if (snap.hasError) {
            return AdminUi.emptyState(
              'Could not load customers. Check your permissions or connection.',
              icon: Icons.cloud_off,
            );
          }

          final all = snap.data ?? const [];
          final q = _query.toLowerCase();
          final list = all.where((c) {
            final matchesFilter = _filter == 'All' ||
                (_filter == 'Active' && !c.blocked) ||
                (_filter == 'Blocked' && c.blocked);
            final matchesQuery = q.isEmpty ||
                c.fullName.toLowerCase().contains(q) ||
                c.email.toLowerCase().contains(q) ||
                c.phone.toLowerCase().contains(q);
            return matchesFilter && matchesQuery;
          }).toList();

          return StreamBuilder<List<AppointmentModel>>(
            stream: AppointmentRepository.instance.streamAllAppointments(),
            builder: (context, apptSnap) {
              final appts = apptSnap.data ?? const [];

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Column(
                      children: [
                        AdminUi.searchBar(
                          'Search name, email or phone',
                          (v) => setState(() => _query = v),
                        ),
                        const SizedBox(height: 10),
                        AdminUi.filterChips(
                          const ['All', 'Active', 'Blocked'],
                          _filter,
                          (v) => setState(() => _filter = v),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 2,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${list.length} registered customer(s)',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AdminColors.mocha.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: list.isEmpty
                        ? AdminUi.emptyState(
                            all.isEmpty
                                ? 'No customers registered yet.'
                                : 'No customers match your search.',
                            icon: Icons.people_outline,
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                            itemCount: list.length,
                            itemBuilder: (context, i) {
                              final c = list[i];
                              final visits = appts
                                  .where((a) =>
                                      a.userId == c.uid &&
                                      a.appointmentStatus ==
                                          AppointmentStatus.completed)
                                  .length;
                              return AdminUi.card(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        CustomerDetailsScreen(customer: c),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 26,
                                      backgroundColor: AdminColors.blushPink
                                          .withValues(alpha: 0.25),
                                      child: Text(
                                        c.fullName.isEmpty
                                            ? '?'
                                            : c.fullName[0].toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: AdminColors.mocha,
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
                                            c.fullName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                              color: AdminColors.mocha,
                                            ),
                                          ),
                                          Text(
                                            c.phone.isNotEmpty
                                                ? '${c.phone} • ${c.email}'
                                                : c.email,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: AdminColors.mocha
                                                  .withValues(alpha: 0.75),
                                            ),
                                          ),
                                          Text(
                                            '$visits completed visit(s)',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AdminColors.mocha
                                                  .withValues(alpha: 0.6),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    AdminUi.statusChip(
                                      c.blocked ? 'Blocked' : 'Active',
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
          );
        },
      ),
    );
  }
}
