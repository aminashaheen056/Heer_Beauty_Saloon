import 'package:flutter/material.dart';

import '../../models/package_model.dart';
import '../../models/service_models.dart';
import '../../services/package_repository.dart';
import '../../services/service_repository.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';

class PackageServicesScreen extends StatefulWidget {
  final PackageModel package;

  const PackageServicesScreen({super.key, required this.package});

  @override
  State<PackageServicesScreen> createState() => _PackageServicesScreenState();
}

class _PackageServicesScreenState extends State<PackageServicesScreen> {
  Future<void> _addServices(
    PackageModel p,
    List<ServiceItemModel> allServices,
  ) async {
    final formKey = GlobalKey<FormState>();
    final available = allServices
        .where((s) => s.active && !p.services.contains(s.name))
        .toList();
    final selected = <ServiceItemModel>{};
    final custom = TextEditingController();

    final ok = await AdminUi.formDialog(
      context,
      title: 'Add Services to Package',
      formKey: formKey,
      confirmText: 'Add',
      fields: (setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (available.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'No additional active services available.',
                style: TextStyle(color: AdminColors.mocha),
              ),
            ),
          ...available.map(
            (s) => CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              activeColor: AdminColors.blushPink,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                s.name,
                style: const TextStyle(color: AdminColors.mocha),
              ),
              subtitle: Text(
                '${s.categoryName}  •  ${HeerFormatters.formatPrice(s.price)}',
                style: const TextStyle(fontSize: 11.5),
              ),
              value: selected.contains(s),
              onChanged: (v) => setState(() {
                if (v == true) {
                  selected.add(s);
                } else {
                  selected.remove(s);
                }
              }),
            ),
          ),
          const SizedBox(height: 10),
          AdminUi.field(
            custom,
            'Or add a custom service name',
            icon: Icons.edit_outlined,
          ),
        ],
      ),
    );

    if (!ok) return;
    final nextNames = [...p.services, ...selected.map((s) => s.name)];
    final nextIds = [...p.serviceIds, ...selected.map((s) => s.id)];
    final extra = custom.text.trim();
    if (extra.isNotEmpty && !nextNames.contains(extra)) {
      nextNames.add(extra);
    }
    await PackageRepository.instance.savePackage(
      p.copyWith(services: nextNames, serviceIds: nextIds),
    );
  }

  Future<void> _remove(PackageModel p, String name) async {
    final ok = await AdminUi.confirm(
      context,
      title: 'Remove service?',
      message: '"$name" will be removed from ${p.name}.',
      confirmText: 'Remove',
      danger: true,
    );
    if (!ok) return;
    final nextNames = List<String>.from(p.services)..remove(name);
    await PackageRepository.instance.savePackage(
      p.copyWith(services: nextNames),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PackageModel>>(
      stream: PackageRepository.instance.streamPackages(),
      builder: (context, pkgSnap) {
        final p = (pkgSnap.data ?? const [])
                .where((item) => item.id == widget.package.id)
                .firstOrNull ??
            widget.package;

        return StreamBuilder<List<ServiceItemModel>>(
          stream: ServiceRepository.instance.streamServices(),
          builder: (context, svcSnap) {
            final allServices = svcSnap.data ?? const [];

            int priceOf(String name) {
              for (final s in allServices) {
                if (s.name == name) return s.price;
              }
              return 0;
            }

            final separateValue = p.services.fold<int>(
              0,
              (sum, name) => sum + priceOf(name),
            );
            final saving = separateValue - p.price;

            return Scaffold(
              backgroundColor: AdminColors.cream,
              appBar: AdminUi.appBar('Package Services'),
              floatingActionButton: AdminUi.fab(
                'Add Services',
                Icons.add,
                () => _addServices(p, allServices),
              ),
              body: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                children: [
                  AdminUi.card(
                    child: Row(
                      children: [
                        AdminUi.thumb(p.imageUrl, size: 64),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                  color: AdminColors.mocha,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${HeerFormatters.formatPrice(p.price)}  •  ${p.validityDays} days validity',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color:
                                      AdminColors.mocha.withValues(alpha: 0.8),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${p.services.length} included service(s)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AdminColors.golden,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (separateValue > 0)
                    AdminUi.card(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.savings_outlined,
                            color: AdminColors.green,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              saving >= 0
                                  ? 'Services are worth ${HeerFormatters.formatPrice(separateValue)} separately - customers save ${HeerFormatters.formatPrice(saving)}.'
                                  : 'Services are worth ${HeerFormatters.formatPrice(separateValue)} separately.',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AdminColors.mocha,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  AdminUi.sectionTitle('Included Services'),
                  if (p.services.isEmpty)
                    AdminUi.emptyState(
                      'No services added yet.\nTap "Add Services" below.',
                      icon: Icons.spa_outlined,
                    )
                  else
                    ...p.services.map(
                      (name) => AdminUi.card(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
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
                                    name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AdminColors.mocha,
                                    ),
                                  ),
                                  if (priceOf(name) > 0)
                                    Text(
                                      HeerFormatters.formatPrice(priceOf(name)),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: AdminColors.mocha
                                            .withValues(alpha: 0.7),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AdminColors.red,
                              ),
                              onPressed: () => _remove(p, name),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
