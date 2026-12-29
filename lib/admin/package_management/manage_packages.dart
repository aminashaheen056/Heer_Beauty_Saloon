import 'package:flutter/material.dart';

import '../../models/package_model.dart';
import '../../services/package_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';
import 'pakage_services.dart';

class ManagePackagesScreen extends StatefulWidget {
  const ManagePackagesScreen({super.key});

  @override
  State<ManagePackagesScreen> createState() => _ManagePackagesScreenState();
}

class _ManagePackagesScreenState extends State<ManagePackagesScreen> {
  Future<void> _openForm({PackageModel? existing}) async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: existing?.name ?? '');
    final desc = TextEditingController(text: existing?.description ?? '');
    final price = TextEditingController(
      text: existing == null ? '' : '${existing.price}',
    );
    final validity = TextEditingController(
      text: existing == null ? '' : '${existing.validityDays}',
    );
    String image = existing?.imageUrl ?? AdminAssets.images.first;
    bool isMembership = existing?.isMembership ?? false;
    bool active = existing?.active ?? true;

    final ok = await AdminUi.formDialog(
      context,
      title: existing == null ? 'Add Package / Membership' : 'Edit Package',
      formKey: formKey,
      fields: (setState) => Column(
        children: [
          AdminUi.field(
            name,
            'Package name',
            validator: AdminUi.validateRequired,
          ),
          AdminUi.field(
            desc,
            'Description',
            maxLines: 3,
            validator: AdminUi.validateRequired,
          ),
          AdminUi.field(
            price,
            'Price (Rs.)',
            keyboardType: TextInputType.number,
            validator: AdminUi.validateNumber,
          ),
          AdminUi.field(
            validity,
            'Validity (days)',
            keyboardType: TextInputType.number,
            validator: AdminUi.validateNumber,
          ),
          AdminImagePicker(
            value: image,
            storageFolder: 'packages',
            onChanged: (v) => setState(() => image = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Membership Plan'),
            value: isMembership,
            activeTrackColor: AdminColors.golden,
            onChanged: (v) => setState(() => isMembership = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Active'),
            value: active,
            activeTrackColor: AdminColors.blushPink,
            onChanged: (v) => setState(() => active = v),
          ),
        ],
      ),
    );

    if (!ok) return;
    final res = await PackageRepository.instance.savePackage(
      PackageModel(
        id: existing?.id ?? '',
        name: name.text.trim(),
        description: desc.text.trim(),
        price: int.parse(price.text.trim()),
        validityDays: int.parse(validity.text.trim()),
        imageUrl: image,
        services: existing?.services ?? const [],
        serviceIds: existing?.serviceIds ?? const [],
        active: active,
        isMembership: isMembership,
      ),
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? (existing == null
              ? 'Package added - tap it to choose included services'
              : 'Package updated')
          : (res.errorMessage ?? 'Could not save package'),
      isError: !res.success,
    );
  }

  Future<void> _delete(PackageModel p) async {
    final ok = await AdminUi.confirm(
      context,
      title: 'Delete package?',
      message:
          '"${p.name}" will be removed. Purchased customer packages remain intact.',
      confirmText: 'Delete',
      danger: true,
    );
    if (!ok) return;
    final res = await PackageRepository.instance.deletePackage(p);
    if (!mounted) return;
    if (!res.success) {
      AdminUi.snack(
        context,
        res.errorMessage ?? 'Could not delete package',
        isError: true,
      );
    }
  }

  void _openServices(PackageModel p) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PackageServicesScreen(package: p)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar('Packages & Memberships'),
      floatingActionButton: AdminUi.fab(
        'Add Package',
        Icons.add,
        () => _openForm(),
      ),
      body: StreamBuilder<List<PackageModel>>(
        stream: PackageRepository.instance.streamPackages(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting &&
              !snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AdminColors.blushPink),
            );
          }
          final list = snap.data ?? const [];
          if (list.isEmpty) {
            return AdminUi.emptyState(
              'No packages or memberships added yet.',
              icon: Icons.card_giftcard,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final p = list[i];
              return AdminUi.card(
                padding: EdgeInsets.zero,
                onTap: () => _openServices(p),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      child: Opacity(
                        opacity: p.active ? 1 : 0.5,
                        child: HeerImage(
                          p.imageUrl,
                          height: 120,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  p.isMembership
                                      ? '${p.name} (Membership)'
                                      : p.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: AdminColors.mocha,
                                  ),
                                ),
                              ),
                              Text(
                                HeerFormatters.formatPrice(p.price),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: AdminColors.blushPink,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            p.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AdminColors.mocha.withValues(alpha: 0.75),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                '${p.validityDays} days  •  ${p.services.length} services',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AdminColors.golden,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              Switch(
                                value: p.active,
                                activeTrackColor: AdminColors.blushPink,
                                onChanged: (v) => PackageRepository.instance
                                    .savePackage(p.copyWith(active: v)),
                              ),
                              PopupMenuButton<String>(
                                icon: const Icon(
                                  Icons.more_vert,
                                  color: AdminColors.mocha,
                                ),
                                onSelected: (v) {
                                  if (v == 'edit') _openForm(existing: p);
                                  if (v == 'services') _openServices(p);
                                  if (v == 'delete') _delete(p);
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Edit details'),
                                  ),
                                  PopupMenuItem(
                                    value: 'services',
                                    child: Text('Manage services'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete'),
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
              );
            },
          );
        },
      ),
    );
  }
}
