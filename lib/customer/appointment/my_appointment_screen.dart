import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../services/appointment_repository.dart';
import '../../services/auth_service.dart';
import '../../theme/heer_theme.dart';
import '../data/app_store.dart';
import '../widgets/customer_nav_shell.dart';
import 'book_appointment.dart';

class AppointmentColors {
  static const Color cream = HeerColors.warmCream;
  static const Color blushPink = HeerColors.dustyRose;
  static const Color white = HeerColors.white;
  static const Color mocha = HeerColors.darkMocha;
  static const Color golden = HeerColors.elegantGold;
  static const Color softBeige = HeerColors.softBeige;
}

class MyAppointmentScreen extends StatefulWidget {
  const MyAppointmentScreen({super.key});

  @override
  State<MyAppointmentScreen> createState() => _MyAppointmentScreenState();
}

class _MyAppointmentScreenState extends State<MyAppointmentScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedStatus = 'All';

  static const List<String> _statusFilters = [
    'All',
    AppointmentStatus.pending,
    AppointmentStatus.upcoming,
    AppointmentStatus.completed,
    AppointmentStatus.cancelled,
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _statusColor(String status) {
    switch (status) {
      case AppointmentStatus.upcoming:
        return Colors.green.shade700;
      case AppointmentStatus.completed:
        return Colors.blue.shade700;
      case AppointmentStatus.cancelled:
        return Colors.red.shade700;
      default:
        return Colors.orange.shade700;
    }
  }

  Future<void> _confirmAndDelete(AppointmentModel appointment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppointmentColors.cream,
        title: const Text(
          'Delete Appointment',
          style: TextStyle(
            color: AppointmentColors.mocha,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to delete your ${appointment.serviceName} '
          'appointment on ${AppStore.longDate(appointment.appointmentDate)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppointmentColors.mocha),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final result =
        await AppointmentRepository.instance.deleteAppointment(appointment.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result.success
                ? 'Appointment deleted successfully.'
                : (result.errorMessage ?? 'Failed to delete appointment.'),
          ),
          backgroundColor:
              result.success ? AppointmentColors.mocha : Colors.red.shade700,
        ),
      );
  }

  void _openEdit(AppointmentModel appointment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookAppointmentScreen(existingAppointment: appointment),
      ),
    );
  }

  void _showAppointmentDetails(AppointmentModel appointment) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppointmentColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppointmentColors.softBeige,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: HeerImage(
                      appointment.image,
                      width: 68,
                      height: 68,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appointment.serviceName,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: AppointmentColors.mocha,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${appointment.serviceCategory} • '
                          '${AppStore.formatPrice(appointment.price.round())}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppointmentColors.golden,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _detailRow('Date', AppStore.longDate(appointment.appointmentDate)),
              _detailRow('Time', appointment.appointmentTime),
              _detailRow('Status', appointment.appointmentStatus),
              _detailRow('Payment', '${appointment.paymentStatus} (${appointment.paymentMethod})'),
              if (appointment.staffName.isNotEmpty)
                _detailRow('Beautician', appointment.staffName),
              if (appointment.customerPhone.isNotEmpty)
                _detailRow('Phone', appointment.customerPhone),
              if (appointment.description.isNotEmpty)
                _detailRow('Notes', appointment.description),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _openEdit(appointment);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppointmentColors.mocha,
                        side: const BorderSide(color: AppointmentColors.mocha),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _confirmAndDelete(appointment);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Delete'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: TextStyle(
                color: AppointmentColors.mocha.withValues(alpha: 0.7),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppointmentColors.mocha,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.uid;
    final inShell = CustomerNavScope.maybeOf(context) != null;

    return Scaffold(
      backgroundColor: AppointmentColors.cream,
      appBar: AppBar(
        automaticallyImplyLeading: !inShell,
        backgroundColor: AppointmentColors.cream,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppointmentColors.mocha),
        title: const Text(
          'My Appointments',
          style: TextStyle(
            color: AppointmentColors.mocha,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BookAppointmentScreen()),
        ),
        backgroundColor: AppointmentColors.blushPink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Book New',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Beauty Schedule',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppointmentColors.mocha,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Real-time updates for your salon appointments.',
              style: TextStyle(fontSize: 14, color: AppointmentColors.mocha),
            ),
            const SizedBox(height: 16),

            // Search Bar
            TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search by service, category, or notes...',
                prefixIcon: const Icon(Icons.search, color: AppointmentColors.golden),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: AppointmentColors.mocha),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppointmentColors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppointmentColors.softBeige),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppointmentColors.softBeige),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Status Filter Chips
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _statusFilters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final status = _statusFilters[index];
                  final selected = _selectedStatus == status;
                  return ChoiceChip(
                    label: Text(status),
                    selected: selected,
                    selectedColor: AppointmentColors.blushPink,
                    backgroundColor: AppointmentColors.white,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppointmentColors.mocha,
                      fontWeight: FontWeight.w600,
                    ),
                    side: const BorderSide(color: AppointmentColors.softBeige),
                    onSelected: (_) => setState(() => _selectedStatus = status),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),

            // Real-time Firestore List
            Expanded(
              child: uid.isEmpty
                  ? const Center(
                      child: Text(
                        'Please log in to view your appointments.',
                        style: TextStyle(color: AppointmentColors.mocha),
                      ),
                    )
                  : StreamBuilder<List<AppointmentModel>>(
                      stream: AppointmentRepository.instance
                          .streamCustomerAppointments(uid),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppointmentColors.blushPink,
                            ),
                          );
                        }

                        if (snapshot.hasError) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.cloud_off,
                                    size: 48,
                                    color: Colors.red.shade400,
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Unable to load appointments right now.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppointmentColors.mocha,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Please check your internet connection or permissions.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppointmentColors.mocha
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        final allItems = snapshot.data ?? [];
                        final filtered = allItems.where((a) {
                          final matchesStatus = _selectedStatus == 'All' ||
                              a.appointmentStatus == _selectedStatus;
                          final matchesSearch = _searchQuery.isEmpty ||
                              a.serviceName.toLowerCase().contains(_searchQuery) ||
                              a.serviceCategory
                                  .toLowerCase()
                                  .contains(_searchQuery) ||
                              a.description.toLowerCase().contains(_searchQuery);
                          return matchesStatus && matchesSearch;
                        }).toList();

                        if (filtered.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 52,
                                  color: AppointmentColors.golden,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  allItems.isEmpty
                                      ? 'No appointments booked yet.'
                                      : 'No appointments match your filter.',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppointmentColors.mocha,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Tap "Book New" to schedule a beauty session.',
                                  style: TextStyle(color: AppointmentColors.mocha),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.separated(
                          padding: const EdgeInsets.only(bottom: 90),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            final badgeColor =
                                _statusColor(item.appointmentStatus);
                            return InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => _showAppointmentDetails(item),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppointmentColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppointmentColors.softBeige,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppointmentColors.mocha
                                          .withValues(alpha: 0.05),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: HeerImage(
                                        item.image,
                                        width: 68,
                                        height: 68,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.serviceName,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        AppointmentColors.mocha,
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: badgeColor
                                                      .withValues(alpha: 0.12),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  item.appointmentStatus,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                    color: badgeColor,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${AppStore.longDate(item.appointmentDate)} • ${item.appointmentTime}',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: AppointmentColors.mocha
                                                  .withValues(alpha: 0.8),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '${item.serviceCategory} • ${AppStore.formatPrice(item.price.round())}',
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                      AppointmentColors.golden,
                                                ),
                                              ),
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.edit_outlined,
                                                      size: 20,
                                                      color: AppointmentColors
                                                          .mocha,
                                                    ),
                                                    tooltip: 'Edit',
                                                    onPressed: () =>
                                                        _openEdit(item),
                                                  ),
                                                  IconButton(
                                                    icon: Icon(
                                                      Icons.delete_outline,
                                                      size: 20,
                                                      color:
                                                          Colors.red.shade600,
                                                    ),
                                                    tooltip: 'Delete',
                                                    onPressed: () =>
                                                        _confirmAndDelete(item),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
