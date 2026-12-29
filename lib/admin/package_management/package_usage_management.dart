import 'package:flutter/material.dart';

import '../../models/package_model.dart';
import '../../models/service_models.dart';
import '../../models/staff_model.dart';
import '../../services/package_repository.dart';
import '../../services/service_repository.dart';
import '../../services/staff_repository.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';

class PackageUsageManagementScreen extends StatefulWidget {
  final PurchasedPackageModel? purchase;

  const PackageUsageManagementScreen({super.key, this.purchase});

  @override
  State<PackageUsageManagementScreen> createState() =>
      _PackageUsageManagementScreenState();
}

class _PackageUsageManagementScreenState
    extends State<PackageUsageManagementScreen> {
  String? _service;
  String _staffId = '';
  String _query = '';
  bool _saving = false;

  Future<void> _redeem(
    PurchasedPackageModel p,
    List<String> services,
    List<StaffMemberModel> staffList,
  ) async {
    if (_saving || services.isEmpty) return;
    setState(() => _saving = true);

    final service = (_service != null && services.contains(_service))
        ? _service!
        : services.first;
    final staff = staffList.where((s) => s.id == _staffId).firstOrNull;

    final res = await PackageRepository.instance.redeemService(
      purchase: p,
      serviceName: service,
      staffId: staff?.id ?? '',
      staffName: staff?.name ?? '',
    );

    if (!mounted) return;
    setState(() {
      _saving = false;
      _service = null;
    });

    AdminUi.snack(
      context,
      res.success
          ? '$service redeemed'
          : (res.errorMessage ?? 'Could not record usage'),
      isError: !res.success,
    );
  }

  Widget _picker(List<PurchasedPackageModel> all) {
    final q = _query.toLowerCase();
    final active = all.where((p) {
      if (p.currentStatus != 'Active') return false;
      return q.isEmpty ||
          p.customerName.toLowerCase().contains(q) ||
          p.packageName.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: AdminUi.searchBar(
            'Search customer or package',
            (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: active.isEmpty
              ? AdminUi.emptyState(
                  'No active purchased packages to manage',
                  icon: Icons.fact_check_outlined,
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  itemCount: active.length,
                  itemBuilder: (context, i) {
                    final p = active[i];
                    return AdminUi.card(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              PackageUsageManagementScreen(purchase: p),
                        ),
                      ),
                      child: Row(
                        children: [
                          AdminUi.thumb(p.imageUrl, size: 54),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                                  '${p.remainingServices} of ${p.totalServices} remaining',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AdminColors.golden,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: AdminColors.mocha,
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _manage(
    PurchasedPackageModel p,
    List<PackageModel> definitions,
    List<ServiceItemModel> activeServices,
    List<StaffMemberModel> activeStaff,
  ) {
    final status = p.currentStatus;
    final def = definitions.where((d) => d.id == p.packageId).firstOrNull ??
        definitions.where((d) => d.name == p.packageName).firstOrNull;
    final services = (def != null && def.services.isNotEmpty)
        ? def.services
        : activeServices.map((s) => s.name).toList();
    final selected = (_service != null && services.contains(_service))
        ? _service
        : (services.isNotEmpty ? services.first : null);
    final staffIds = ['', ...activeStaff.map((s) => s.id)];
    final canRedeem =
        status == 'Active' && p.remainingServices > 0 && services.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AdminUi.card(
          child: Row(
            children: [
              AdminUi.thumb(p.imageUrl, size: 60),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.packageName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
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
                        color: AdminColors.mocha.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              AdminUi.statusChip(status),
            ],
          ),
        ),
        AdminUi.statRow(
          AdminUi.statCard(
            icon: Icons.check_circle_outline,
            label: 'Used',
            value: '${p.totalServices - p.remainingServices}',
            color: AdminColors.green,
          ),
          AdminUi.statCard(
            icon: Icons.hourglass_empty,
            label: 'Remaining',
            value: '${p.remainingServices}',
            color: AdminColors.orange,
          ),
        ),
        AdminUi.sectionTitle('Record Usage'),
        if (!canRedeem)
          AdminUi.card(
            child: Text(
              services.isEmpty
                  ? 'No services configured for this package.'
                  : (status == 'Active'
                      ? 'All services in this package have been used.'
                      : 'This package is $status, so no more services can be redeemed.'),
              style: const TextStyle(color: AdminColors.mocha),
            ),
          )
        else ...[
          AdminUi.dropdown<String>(
            value: selected,
            items: services,
            label: 'Service redeemed',
            icon: Icons.spa_outlined,
            onChanged: (v) => setState(() => _service = v),
          ),
          AdminUi.dropdown<String>(
            value: staffIds.contains(_staffId) ? _staffId : '',
            items: staffIds,
            label: 'Performed by',
            icon: Icons.badge_outlined,
            itemLabel: (id) => id.isEmpty
                ? 'Not specified'
                : activeStaff.firstWhere((s) => s.id == id).name,
            onChanged: (v) => setState(() => _staffId = v ?? ''),
          ),
          AdminUi.primaryButton(
            _saving ? 'SAVING...' : 'REDEEM 1 SERVICE',
            _saving ? null : () => _redeem(p, services, activeStaff),
            icon: Icons.done,
          ),
        ],
        AdminUi.sectionTitle('Usage Log'),
        if (p.usage.isEmpty)
          AdminUi.card(
            child: const Text(
              'Nothing redeemed yet',
              style: TextStyle(color: AdminColors.mocha),
            ),
          )
        else
          ...p.usage.reversed.map(
            (u) => AdminUi.card(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AdminColors.green,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          u.service,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AdminColors.mocha,
                          ),
                        ),
                        Text(
                          '${HeerFormatters.longDate(u.date)}${u.staffName.isEmpty ? '' : '  •  ${u.staffName}'}',
                          style: TextStyle(
                            fontSize: 12,
                            color: AdminColors.mocha.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PurchasedPackageModel>>(
      stream: PackageRepository.instance.streamAllPurchasedPackages(),
      builder: (context, purSnap) {
        final purchased = purSnap.data ?? const [];
        final target = widget.purchase == null
            ? null
            : (purchased
                    .where((e) => e.id == widget.purchase!.id)
                    .firstOrNull ??
                widget.purchase);

        return Scaffold(
          backgroundColor: AdminColors.cream,
          appBar: AdminUi.appBar(
            target == null ? 'Package Usage' : 'Record Usage',
          ),
          body: target == null
              ? _picker(purchased)
              : StreamBuilder<List<PackageModel>>(
                  stream: PackageRepository.instance.streamPackages(),
                  builder: (context, pkgSnap) =>
                      StreamBuilder<List<ServiceItemModel>>(
                    stream: ServiceRepository.instance
                        .streamServices(activeOnly: true),
                    builder: (context, svcSnap) =>
                        StreamBuilder<List<StaffMemberModel>>(
                      stream:
                          StaffRepository.instance.streamStaff(activeOnly: true),
                      builder: (context, staffSnap) => _manage(
                        target,
                        pkgSnap.data ?? const [],
                        svcSnap.data ?? const [],
                        staffSnap.data ?? const [],
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
