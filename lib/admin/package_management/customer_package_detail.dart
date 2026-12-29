import 'package:flutter/material.dart';

import '../../models/package_model.dart';
import '../../services/package_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';
import 'package_usage_management.dart';

class CustomerPackageDetailScreen extends StatefulWidget {
  final PurchasedPackageModel purchase;

  const CustomerPackageDetailScreen({super.key, required this.purchase});

  @override
  State<CustomerPackageDetailScreen> createState() =>
      _CustomerPackageDetailScreenState();
}

class _CustomerPackageDetailScreenState
    extends State<CustomerPackageDetailScreen> {
  Future<void> _extend(PurchasedPackageModel p) async {
    final res = await PackageRepository.instance.extendValidity(p, days: 7);
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? 'Validity extended by 7 days'
          : (res.errorMessage ?? 'Could not extend validity'),
      isError: !res.success,
    );
  }

  Future<void> _cancel(PurchasedPackageModel p) async {
    final ok = await AdminUi.confirm(
      context,
      title: 'Cancel package?',
      message:
          '${p.customerName}\'s ${p.packageName} will be cancelled and its remaining services can no longer be used.',
      confirmText: 'Cancel package',
      danger: true,
    );
    if (!ok) return;
    await PackageRepository.instance.cancelPurchasedPackage(p);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PurchasedPackageModel>>(
      stream: PackageRepository.instance.streamAllPurchasedPackages(),
      builder: (context, purSnap) {
        final p = (purSnap.data ?? const [])
                .where((e) => e.id == widget.purchase.id)
                .firstOrNull ??
            widget.purchase;
        final status = p.currentStatus;
        final used = p.totalServices - p.remainingServices;
        final progress = p.totalServices == 0 ? 0.0 : used / p.totalServices;

        return StreamBuilder<List<PackageModel>>(
          stream: PackageRepository.instance.streamPackages(),
          builder: (context, defSnap) {
            final def = (defSnap.data ?? const [])
                    .where((d) => d.id == p.packageId)
                    .firstOrNull ??
                (defSnap.data ?? const [])
                    .where((d) => d.name == p.packageName)
                    .firstOrNull;
            final usedNames = p.usage.map((u) => u.service).toList();

            return Scaffold(
              backgroundColor: AdminColors.cream,
              appBar: AdminUi.appBar('Package Details'),
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: HeerImage(
                      p.imageUrl,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          p.packageName,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: AdminColors.mocha,
                          ),
                        ),
                      ),
                      AdminUi.statusChip(status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AdminUi.card(
                    child: Column(
                      children: [
                        AdminUi.infoRow(
                          Icons.person_outline,
                          'Customer',
                          p.customerName,
                        ),
                        AdminUi.infoRow(
                          Icons.payments_outlined,
                          'Price',
                          HeerFormatters.formatPrice(p.price),
                        ),
                        AdminUi.infoRow(
                          Icons.calendar_today,
                          'Purchased',
                          HeerFormatters.longDate(p.purchaseDate),
                        ),
                        AdminUi.infoRow(
                          Icons.event_busy,
                          'Expires',
                          HeerFormatters.longDate(p.expiryDate),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: AdminColors.softBeige,
                            color: AdminColors.blushPink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$used of ${p.totalServices} services used  •  ${p.remainingServices} remaining',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AdminColors.mocha,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (def != null && def.services.isNotEmpty) ...[
                    AdminUi.sectionTitle('Included Services'),
                    AdminUi.card(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: def.services.map((s) {
                          final done = usedNames.contains(s);
                          return Chip(
                            avatar: Icon(
                              done
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                              size: 16,
                              color: done
                                  ? AdminColors.green
                                  : AdminColors.mocha,
                            ),
                            label: Text(s, style: const TextStyle(fontSize: 12)),
                            backgroundColor: Colors.white,
                            side: const BorderSide(
                              color: AdminColors.softBeige,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                  AdminUi.sectionTitle('Usage History'),
                  if (p.usage.isEmpty)
                    AdminUi.card(
                      child: const Center(
                        child: Padding(
                          padding: EdgeInsets.all(10),
                          child: Text(
                            'No services used yet',
                            style: TextStyle(color: AdminColors.mocha),
                          ),
                        ),
                      ),
                    )
                  else
                    ...p.usage.reversed.map(
                      (u) => AdminUi.card(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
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
                                      color: AdminColors.mocha
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  if (status == 'Active')
                    AdminUi.primaryButton(
                      'RECORD SERVICE USAGE',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              PackageUsageManagementScreen(purchase: p),
                        ),
                      ),
                      icon: Icons.fact_check_outlined,
                    ),
                  if (status == 'Active' || status == 'Expired') ...[
                    const SizedBox(height: 10),
                    AdminUi.primaryButton(
                      'EXTEND VALIDITY (+7 DAYS)',
                      () => _extend(p),
                      icon: Icons.more_time,
                      color: AdminColors.golden,
                    ),
                  ],
                  if (status == 'Active') ...[
                    const SizedBox(height: 10),
                    AdminUi.primaryButton(
                      'CANCEL PACKAGE',
                      () => _cancel(p),
                      icon: Icons.cancel_outlined,
                      color: AdminColors.red,
                    ),
                  ],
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
