import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../models/customer_model.dart';
import '../../models/package_model.dart';
import '../../models/payment_models.dart';
import '../../services/appointment_repository.dart';
import '../../services/customer_repository.dart';
import '../../services/package_repository.dart';
import '../../services/payment_repository.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';
import '../appointment_management/appointments_detail.dart';
import 'customer_finance.dart';

class CustomerDetailsScreen extends StatefulWidget {
  final CustomerModel customer;

  const CustomerDetailsScreen({super.key, required this.customer});

  @override
  State<CustomerDetailsScreen> createState() => _CustomerDetailsScreenState();
}

class _CustomerDetailsScreenState extends State<CustomerDetailsScreen> {
  Future<void> _edit(CustomerModel c) async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: c.fullName);
    final phone = TextEditingController(text: c.phone);
    final address = TextEditingController(text: c.address);

    final ok = await AdminUi.formDialog(
      context,
      title: 'Edit Customer',
      formKey: formKey,
      fields: (_) => Column(
        children: [
          AdminUi.field(
            name,
            'Full name',
            icon: Icons.person_outline,
            validator: AdminUi.validateRequired,
          ),
          AdminUi.field(
            phone,
            'Phone number',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ),
          AdminUi.field(
            address,
            'Address',
            icon: Icons.location_on_outlined,
          ),
        ],
      ),
    );

    if (!ok) return;
    final res = await CustomerRepository.instance.updateProfile(
      uid: c.uid,
      fullName: name.text.trim(),
      phone: phone.text.trim(),
      address: address.text.trim(),
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? 'Customer profile updated'
          : (res.errorMessage ?? 'Update failed'),
      isError: !res.success,
    );
  }

  Future<void> _toggleBlock(CustomerModel c) async {
    final blocking = !c.blocked;
    final ok = await AdminUi.confirm(
      context,
      title: blocking ? 'Block customer?' : 'Unblock customer?',
      message: blocking
          ? '${c.fullName} will no longer be able to book appointments.'
          : '${c.fullName} will be able to book appointments again.',
      confirmText: blocking ? 'Block' : 'Unblock',
      danger: blocking,
    );
    if (!ok) return;
    final res = await CustomerRepository.instance.setBlocked(
      uid: c.uid,
      blocked: blocking,
      customerName: c.fullName,
    );
    if (!mounted) return;
    if (!res.success) {
      AdminUi.snack(
        context,
        res.errorMessage ?? 'Could not update status',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CustomerModel?>(
      stream: CustomerRepository.instance.streamCustomer(widget.customer.uid),
      builder: (context, custSnap) {
        final c = custSnap.data ?? widget.customer;
        return StreamBuilder<List<AppointmentModel>>(
          stream:
              AppointmentRepository.instance.streamCustomerAppointments(c.uid),
          builder: (context, apptSnap) {
            final appts = apptSnap.data ?? const [];
            final completed = appts
                .where((a) => a.appointmentStatus == AppointmentStatus.completed)
                .length;

            return StreamBuilder<List<PaymentTransactionModel>>(
              stream:
                  PaymentRepository.instance.streamCustomerTransactions(c.uid),
              builder: (context, txSnap) {
                final txns = txSnap.data ?? const [];
                final spent =
                    txns.fold<int>(0, (s, t) => s + t.collectedAmount);

                return StreamBuilder<List<PurchasedPackageModel>>(
                  stream: PackageRepository.instance
                      .streamCustomerPurchasedPackages(c.uid),
                  builder: (context, pkgSnap) {
                    final pkgs = pkgSnap.data ?? const [];
                    final activePkgs =
                        pkgs.where((p) => p.currentStatus == 'Active').length;

                    return Scaffold(
                      backgroundColor: AdminColors.cream,
                      appBar: AdminUi.appBar(
                        'Customer Details',
                        actions: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _edit(c),
                          ),
                        ],
                      ),
                      body: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Center(
                            child: CircleAvatar(
                              radius: 44,
                              backgroundColor: AdminColors.blushPink
                                  .withValues(alpha: 0.25),
                              child: Text(
                                c.fullName.isEmpty
                                    ? '?'
                                    : c.fullName[0].toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: AdminColors.mocha,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            c.fullName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AdminColors.mocha,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Center(
                            child: AdminUi.statusChip(
                              c.blocked ? 'Blocked' : 'Active',
                            ),
                          ),
                          const SizedBox(height: 16),
                          AdminUi.statRow(
                            AdminUi.statCard(
                              icon: Icons.event_available,
                              label: 'Completed visits',
                              value: '$completed',
                              color: AdminColors.blue,
                            ),
                            AdminUi.statCard(
                              icon: Icons.account_balance_wallet,
                              label: 'Total paid',
                              value: HeerFormatters.formatPrice(spent),
                              color: AdminColors.green,
                            ),
                          ),
                          AdminUi.card(
                            child: Column(
                              children: [
                                AdminUi.infoRow(
                                  Icons.phone_outlined,
                                  'Phone',
                                  c.phone,
                                ),
                                AdminUi.infoRow(
                                  Icons.email_outlined,
                                  'Email',
                                  c.email,
                                ),
                                AdminUi.infoRow(
                                  Icons.location_on_outlined,
                                  'Address',
                                  c.address,
                                ),
                                if (c.createdAt != null)
                                  AdminUi.infoRow(
                                    Icons.calendar_month,
                                    'Joined',
                                    HeerFormatters.longDate(c.createdAt!),
                                  ),
                                AdminUi.infoRow(
                                  Icons.card_giftcard,
                                  'Packages',
                                  '$activePkgs active (${pkgs.length} total)',
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: AdminUi.primaryButton(
                                  'FINANCE',
                                  () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          CustomerFinanceScreen(customer: c),
                                    ),
                                  ),
                                  icon: Icons.account_balance_wallet_outlined,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: AdminUi.primaryButton(
                                  c.blocked ? 'UNBLOCK' : 'BLOCK',
                                  () => _toggleBlock(c),
                                  icon: c.blocked
                                      ? Icons.lock_open
                                      : Icons.block,
                                  color: c.blocked
                                      ? AdminColors.green
                                      : AdminColors.red,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          AdminUi.sectionTitle('Purchased Packages'),
                          if (pkgs.isEmpty)
                            AdminUi.card(
                              child: const Text(
                                'No packages purchased yet',
                                style: TextStyle(color: AdminColors.mocha),
                              ),
                            )
                          else
                            ...pkgs.map(
                              (p) => AdminUi.card(
                                child: Row(
                                  children: [
                                    AdminUi.thumb(p.imageUrl, size: 44),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            p.packageName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: AdminColors.mocha,
                                            ),
                                          ),
                                          Text(
                                            '${p.remainingServices}/${p.totalServices} left • Expires ${HeerFormatters.shortDate(p.expiryDate)}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AdminColors.mocha
                                                  .withValues(alpha: 0.7),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    AdminUi.statusChip(p.currentStatus),
                                  ],
                                ),
                              ),
                            ),
                          AdminUi.sectionTitle('Appointment History'),
                          if (appts.isEmpty)
                            AdminUi.card(
                              child: const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(10),
                                  child: Text(
                                    'No appointments yet',
                                    style: TextStyle(color: AdminColors.mocha),
                                  ),
                                ),
                              ),
                            )
                          else
                            ...appts.take(10).map(
                                  (a) => AdminUi.card(
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            AppointmentsDetailScreen(
                                          appointment: a,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        AdminUi.thumb(a.image, size: 46),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                a.serviceName,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: AdminColors.mocha,
                                                ),
                                              ),
                                              Text(
                                                '${HeerFormatters.longDate(a.appointmentDate)}  •  ${a.appointmentTime}',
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
          },
        );
      },
    );
  }
}
