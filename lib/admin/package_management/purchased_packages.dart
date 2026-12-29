import 'package:flutter/material.dart';

import '../../models/customer_model.dart';
import '../../models/package_model.dart';
import '../../models/salon_settings_model.dart';
import '../../services/customer_repository.dart';
import '../../services/package_repository.dart';
import '../../services/salon_settings_repository.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';
import 'customer_package_detail.dart';

class AdminPurchasedPackagesScreen extends StatefulWidget {
  const AdminPurchasedPackagesScreen({super.key});

  @override
  State<AdminPurchasedPackagesScreen> createState() =>
      _AdminPurchasedPackagesScreenState();
}

class _AdminPurchasedPackagesScreenState
    extends State<AdminPurchasedPackagesScreen> {
  static const filters = ['All', 'Active', 'Completed', 'Expired', 'Cancelled'];

  String _filter = 'All';
  String _query = '';

  Future<void> _sellPackage(
    List<CustomerModel> customers,
    List<PackageModel> packages,
    List<String> paymentMethods,
  ) async {
    final activeCustomers = customers.where((c) => !c.blocked).toList();
    final activePackages =
        packages.where((p) => p.active && p.services.isNotEmpty).toList();

    if (activeCustomers.isEmpty || activePackages.isEmpty) {
      AdminUi.snack(
        context,
        'Need at least one registered customer and one active package with services.',
        isError: true,
      );
      return;
    }

    final methods = paymentMethods.isEmpty
        ? SalonSettings.supportedPaymentMethods
        : paymentMethods;

    final formKey = GlobalKey<FormState>();
    CustomerModel customer = activeCustomers.first;
    PackageModel package = activePackages.first;
    String method = methods.first;

    final ok = await AdminUi.formDialog(
      context,
      title: 'Sell Package',
      formKey: formKey,
      confirmText: 'Sell',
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
          AdminUi.dropdown<PackageModel>(
            value: package,
            items: activePackages,
            label: 'Package',
            icon: Icons.card_giftcard,
            itemLabel: (p) =>
                '${p.name} (${HeerFormatters.formatPrice(p.price)})',
            onChanged: (v) => setState(() => package = v ?? package),
          ),
          AdminUi.dropdown<String>(
            value: method,
            items: methods,
            label: 'Payment method',
            icon: Icons.payments_outlined,
            onChanged: (v) => setState(() => method = v ?? method),
          ),
          Text(
            '${package.services.length} service(s), valid for ${package.validityDays} days. Recorded in Firestore as Paid.',
            style: TextStyle(
              fontSize: 12,
              color: AdminColors.mocha.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );

    if (!ok) return;
    final res = await PackageRepository.instance.purchasePackage(
      userId: customer.uid,
      customerName: customer.fullName,
      customerEmail: customer.email,
      package: package,
      paymentMethod: method,
      markPaidImmediately: true,
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? '${package.name} sold to ${customer.fullName}'
          : (res.errorMessage ?? 'Could not sell package'),
      isError: !res.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PurchasedPackageModel>>(
      stream: PackageRepository.instance.streamAllPurchasedPackages(),
      builder: (context, snap) {
        final all = snap.data ?? const [];
        final q = _query.toLowerCase();
        final list = all.where((p) {
          final matchesFilter = _filter == 'All' || p.currentStatus == _filter;
          final matchesQuery = q.isEmpty ||
              p.customerName.toLowerCase().contains(q) ||
              p.packageName.toLowerCase().contains(q);
          return matchesFilter && matchesQuery;
        }).toList();

        return Scaffold(
          backgroundColor: AdminColors.cream,
          appBar: AdminUi.appBar('Purchased Packages'),
          floatingActionButton: StreamBuilder<List<CustomerModel>>(
            stream: CustomerRepository.instance.streamCustomers(),
            builder: (context, custSnap) => StreamBuilder<List<PackageModel>>(
              stream: PackageRepository.instance.streamPackages(activeOnly: true),
              builder: (context, pkgSnap) => StreamBuilder<SalonSettings>(
                stream: SalonSettingsRepository.instance.streamSettings(),
                builder: (context, setSnap) => AdminUi.fab(
                  'Sell Package',
                  Icons.sell_outlined,
                  () => _sellPackage(
                    custSnap.data ?? const [],
                    pkgSnap.data ?? const [],
                    setSnap.data?.effectivePaymentMethods ?? const [],
                  ),
                ),
              ),
            ),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Column(
                  children: [
                    AdminUi.searchBar(
                      'Search customer or package',
                      (v) => setState(() => _query = v),
                    ),
                    const SizedBox(height: 10),
                    AdminUi.filterChips(
                      filters,
                      _filter,
                      (v) => setState(() => _filter = v),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: (snap.connectionState == ConnectionState.waiting &&
                        !snap.hasData)
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AdminColors.blushPink,
                        ),
                      )
                    : list.isEmpty
                        ? AdminUi.emptyState(
                            'No purchased packages found',
                            icon: Icons.shopping_bag_outlined,
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 90),
                            itemCount: list.length,
                            itemBuilder: (context, i) {
                              final p = list[i];
                              final used = p.totalServices - p.remainingServices;
                              final progress = p.totalServices == 0
                                  ? 0.0
                                  : used / p.totalServices;
                              return AdminUi.card(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        CustomerPackageDetailScreen(
                                      purchase: p,
                                    ),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        AdminUi.thumb(p.imageUrl, size: 54),
                                        const SizedBox(width: 12),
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
                                                p.customerName,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  color: AdminColors.mocha,
                                                ),
                                              ),
                                              Text(
                                                'Expires ${HeerFormatters.shortDate(p.expiryDate)}',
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
                                    const SizedBox(height: 10),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 7,
                                        backgroundColor: AdminColors.softBeige,
                                        color: AdminColors.blushPink,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '$used of ${p.totalServices} services used  •  ${p.remainingServices} remaining',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AdminColors.mocha
                                            .withValues(alpha: 0.75),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}
