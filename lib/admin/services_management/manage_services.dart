import 'package:flutter/material.dart';

import '../../models/service_models.dart';
import '../../services/catalog_initializer.dart';
import '../../services/category_repository.dart';
import '../../services/service_repository.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';
import 'approved_catalog_assistant.dart';
import 'manage_Services_catogories.dart';

/// Manages individual salon services linked strictly to Main Category -> Subcategory.
class ManageServicesScreen extends StatefulWidget {
  const ManageServicesScreen({super.key});

  @override
  State<ManageServicesScreen> createState() => _ManageServicesScreenState();
}

class _ManageServicesScreenState extends State<ManageServicesScreen> {
  String _categoryId = 'All';
  String _subcategoryId = 'All';
  String _query = '';
  bool _initializingCatalog = false;

  Future<void> _initializeCatalog() async {
    if (_initializingCatalog) return;
    setState(() => _initializingCatalog = true);
    final res = await CatalogInitializer.instance.initializeApprovedCatalog(
      verifyMissingOnly: true,
    );
    if (!mounted) return;
    setState(() => _initializingCatalog = false);
    AdminUi.snack(context, res.message, isError: !res.success);
  }

  Future<void> _toggleFlags(
    String id, {
    bool? active,
    bool? available,
  }) async {
    final res = await ServiceRepository.instance.updateServiceFlags(
      id,
      active: active,
      available: available,
    );
    if (!mounted) return;
    if (!res.success) {
      AdminUi.snack(
        context,
        res.errorMessage ?? 'Could not update service status.',
        isError: true,
      );
    }
  }

  Future<void> _openForm({
    required List<ServiceCategoryModel> categories,
    required List<ServiceSubcategoryModel> subcategories,
    ServiceItemModel? existing,
  }) async {
    if (categories.isEmpty || subcategories.isEmpty) {
      AdminUi.snack(
        context,
        'Create at least one Main Category and Subcategory first.',
        isError: true,
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: existing?.name ?? '');
    final desc = TextEditingController(text: existing?.description ?? '');
    final price = TextEditingController(
      text: existing == null ? '' : '${existing.price}',
    );
    final duration = TextEditingController(
      text: existing == null ? '' : '${existing.durationMinutes}',
    );

    String catId = existing?.categoryId ?? categories.first.id;
    if (!categories.any((c) => c.id == catId)) {
      catId = categories.first.id;
    }

    List<ServiceSubcategoryModel> subsFor(String cid) =>
        subcategories.where((s) => s.categoryId == cid).toList();

    var catSubs = subsFor(catId);
    if (catSubs.isEmpty) {
      catId = subcategories.first.categoryId;
      catSubs = subsFor(catId);
    }

    String subId = existing?.subcategoryId ?? catSubs.first.id;
    if (!catSubs.any((s) => s.id == subId)) {
      subId = catSubs.first.id;
    }

    String image = existing?.imageUrl ?? AdminAssets.images.first;
    bool active = existing?.active ?? true;
    bool available = existing?.available ?? true;

    final ok = await AdminUi.formDialog(
      context,
      title: existing == null ? 'Add Service' : 'Edit Service',
      formKey: formKey,
      fields: (setState) {
        final currentSubs = subsFor(catId);
        return Column(
          children: [
            AdminUi.field(
              name,
              'Service name',
              validator: AdminUi.validateRequired,
            ),
            AdminUi.dropdown<String>(
              value: catId,
              items: categories.map((c) => c.id).toList(),
              label: 'Main Category',
              itemLabel: (id) =>
                  categories.firstWhere((c) => c.id == id).name,
              onChanged: (v) {
                if (v == null) return;
                setState(() {
                  catId = v;
                  final nextSubs = subsFor(catId);
                  subId = nextSubs.isNotEmpty ? nextSubs.first.id : '';
                });
              },
            ),
            if (currentSubs.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'No subcategories under this category. Add a subcategory first.',
                  style: TextStyle(color: AdminColors.red, fontSize: 12.5),
                ),
              )
            else
              AdminUi.dropdown<String>(
                value: subId,
                items: currentSubs.map((s) => s.id).toList(),
                label: 'Subcategory',
                itemLabel: (id) =>
                    currentSubs.firstWhere((s) => s.id == id).name,
                onChanged: (v) => setState(() => subId = v ?? subId),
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
              duration,
              'Duration (minutes)',
              keyboardType: TextInputType.number,
              validator: AdminUi.validateNumber,
            ),
            AdminImagePicker(
              value: image,
              storageFolder: 'services',
              onChanged: (v) => setState(() => image = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Service Active',
                style: TextStyle(
                  color: AdminColors.mocha,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: const Text(
                'Visible for new customer bookings (historical records always remain intact)',
                style: TextStyle(fontSize: 12),
              ),
              value: active,
              activeTrackColor: AdminColors.blushPink,
              onChanged: (v) => setState(() => active = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Available Now',
                style: TextStyle(
                  color: AdminColors.mocha,
                  fontWeight: FontWeight.w600,
                ),
              ),
              value: available,
              activeTrackColor: AdminColors.green,
              onChanged: (v) => setState(() => available = v),
            ),
          ],
        );
      },
    );

    if (!ok) return;
    if (subId.isEmpty) {
      if (mounted) {
        AdminUi.snack(
          context,
          'Selected main category has no subcategory.',
          isError: true,
        );
      }
      return;
    }

    final cat = categories.firstWhere((c) => c.id == catId);
    final sub = subcategories.firstWhere((s) => s.id == subId);

    final res = await ServiceRepository.instance.saveService(
      ServiceItemModel(
        id: existing?.id ?? '',
        categoryId: cat.id,
        categoryName: cat.name,
        subcategoryId: sub.id,
        subcategoryName: sub.name,
        name: name.text.trim(),
        description: desc.text.trim(),
        price: int.parse(price.text.trim()),
        durationMinutes: int.parse(duration.text.trim()),
        imageUrl: image,
        active: active,
        available: available,
      ),
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? (existing == null ? 'Service added' : 'Service updated')
          : (res.errorMessage ?? 'Could not save service'),
      isError: !res.success,
    );
  }

  Future<void> _delete(ServiceItemModel s) async {
    final ok = await AdminUi.confirm(
      context,
      title: 'Delete service?',
      message:
          '"${s.name}" will be removed from the catalog. Past appointments remain intact.',
      confirmText: 'Delete',
      danger: true,
    );
    if (!ok) return;
    final res = await ServiceRepository.instance.deleteService(s);
    if (!mounted) return;
    if (!res.success) {
      AdminUi.snack(
        context,
        res.errorMessage ?? 'Could not delete service',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ServiceCategoryModel>>(
      stream: CategoryRepository.instance.streamCategories(),
      builder: (context, catSnap) {
        final cats = catSnap.data ?? const [];
        return StreamBuilder<List<ServiceSubcategoryModel>>(
          stream: CategoryRepository.instance.streamSubcategories(),
          builder: (context, subSnap) {
            final subs = subSnap.data ?? const [];
            return StreamBuilder<List<ServiceItemModel>>(
              stream: ServiceRepository.instance.streamServices(),
              builder: (context, svcSnap) {
                final all = svcSnap.data ?? const [];
                if (_categoryId != 'All' &&
                    !cats.any((c) => c.id == _categoryId)) {
                  _categoryId = 'All';
                  _subcategoryId = 'All';
                }
                final visibleSubs = _categoryId == 'All'
                    ? subs
                    : subs.where((s) => s.categoryId == _categoryId).toList();
                if (_subcategoryId != 'All' &&
                    !visibleSubs.any((s) => s.id == _subcategoryId)) {
                  _subcategoryId = 'All';
                }

                final q = _query.toLowerCase();
                final list = all.where((s) {
                  final matchesCat =
                      _categoryId == 'All' || s.categoryId == _categoryId;
                  final matchesSub = _subcategoryId == 'All' ||
                      s.subcategoryId == _subcategoryId;
                  final matchesQuery = q.isEmpty ||
                      s.name.toLowerCase().contains(q) ||
                      s.categoryName.toLowerCase().contains(q) ||
                      s.subcategoryName.toLowerCase().contains(q);
                  return matchesCat && matchesSub && matchesQuery;
                }).toList();

                return Scaffold(
                  backgroundColor: AdminColors.cream,
                  appBar: AdminUi.appBar(
                    'Manage Services',
                    actions: [
                      IconButton(
                        tooltip: 'Initialize Initial Catalogue',
                        icon: _initializingCatalog
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AdminColors.mocha,
                                ),
                              )
                            : const Icon(Icons.playlist_add_check_outlined),
                        onPressed:
                            _initializingCatalog ? null : _initializeCatalog,
                      ),
                      IconButton(
                        tooltip: 'Categories & Subcategories',
                        icon: const Icon(Icons.category_outlined),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const ManageServiceCategoriesScreen(),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Approved Catalog Setup',
                        icon: const Icon(Icons.auto_awesome_outlined),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const ApprovedCatalogAssistantScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  floatingActionButton: AdminUi.fab(
                    'Add Service',
                    Icons.add,
                    () => _openForm(categories: cats, subcategories: subs),
                  ),
                  body: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: Column(
                          children: [
                            AdminUi.searchBar(
                              'Search services, categories, subcategories',
                              (v) => setState(() => _query = v),
                            ),
                            const SizedBox(height: 10),
                            AdminUi.filterChips(
                              ['All', ...cats.map((c) => c.name)],
                              _categoryId == 'All'
                                  ? 'All'
                                  : cats
                                      .firstWhere((c) => c.id == _categoryId)
                                      .name,
                              (label) {
                                setState(() {
                                  if (label == 'All') {
                                    _categoryId = 'All';
                                  } else {
                                    _categoryId = cats
                                        .firstWhere((c) => c.name == label)
                                        .id;
                                  }
                                  _subcategoryId = 'All';
                                });
                              },
                            ),
                            if (visibleSubs.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              AdminUi.filterChips(
                                ['All', ...visibleSubs.map((s) => s.name)],
                                _subcategoryId == 'All'
                                    ? 'All'
                                    : visibleSubs
                                        .firstWhere(
                                            (s) => s.id == _subcategoryId)
                                        .name,
                                (label) {
                                  setState(() {
                                    if (label == 'All') {
                                      _subcategoryId = 'All';
                                    } else {
                                      _subcategoryId = visibleSubs
                                          .firstWhere((s) => s.name == label)
                                          .id;
                                    }
                                  });
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                      Expanded(
                        child: (svcSnap.connectionState ==
                                    ConnectionState.waiting &&
                                !svcSnap.hasData)
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: AdminColors.blushPink,
                                ),
                              )
                            : list.isEmpty
                                ? AdminUi.emptyState(
                                    all.isEmpty
                                        ? 'No services added yet'
                                        : 'No services match your filter',
                                    subtitle: all.isEmpty
                                        ? 'Add services manually or open Approved Catalog Setup.'
                                        : null,
                                    icon: Icons.spa_outlined,
                                    action: all.isEmpty
                                        ? ElevatedButton.icon(
                                            onPressed: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const ApprovedCatalogAssistantScreen(),
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.auto_awesome_outlined,
                                            ),
                                            label: const Text(
                                              'Approved Catalog Setup',
                                            ),
                                          )
                                        : null,
                                  )
                                : ListView.builder(
                                    padding: const EdgeInsets.fromLTRB(
                                        16, 6, 16, 90),
                                    itemCount: list.length,
                                    itemBuilder: (context, i) {
                                      final s = list[i];
                                      return AdminUi.card(
                                        child: Row(
                                          children: [
                                            Opacity(
                                              opacity: s.active ? 1 : 0.5,
                                              child: AdminUi.thumb(
                                                s.imageUrl,
                                                size: 64,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    s.name,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 15,
                                                      color: AdminColors.mocha,
                                                    ),
                                                  ),
                                                  Text(
                                                    '${s.categoryName} › ${s.subcategoryName}',
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: AdminColors.golden,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    s.isConfigured
                                                        ? '${HeerFormatters.formatPrice(s.price)}  •  ${HeerFormatters.durationText(s.durationMinutes)}'
                                                        : 'Price pending  •  ${s.durationMinutes > 0 ? HeerFormatters.durationText(s.durationMinutes) : 'Duration pending'}',
                                                    style: TextStyle(
                                                      fontSize: 12.5,
                                                      color: s.isConfigured
                                                          ? AdminColors.mocha
                                                              .withValues(
                                                                  alpha: 0.8)
                                                          : AdminColors.orange,
                                                      fontWeight: s.isConfigured
                                                          ? FontWeight.normal
                                                          : FontWeight.w600,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Wrap(
                                                    spacing: 6,
                                                    runSpacing: 4,
                                                    children: [
                                                      InkWell(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(20),
                                                        onTap: () => _toggleFlags(
                                                          s.id,
                                                          available:
                                                              !s.available,
                                                        ),
                                                        child:
                                                            AdminUi.statusChip(
                                                          s.available
                                                              ? 'Available'
                                                              : 'Unavailable',
                                                        ),
                                                      ),
                                                      if (!s.isConfigured)
                                                        AdminUi.statusChip(
                                                          'Price Pending',
                                                        ),
                                                      if (!s.active)
                                                        AdminUi.statusChip(
                                                            'Inactive'),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Switch(
                                              value: s.active,
                                              activeTrackColor:
                                                  AdminColors.blushPink,
                                              onChanged: (v) => _toggleFlags(
                                                s.id,
                                                active: v,
                                              ),
                                            ),
                                            PopupMenuButton<String>(
                                              icon: const Icon(
                                                Icons.more_vert,
                                                color: AdminColors.mocha,
                                              ),
                                              onSelected: (v) {
                                                if (v == 'edit') {
                                                  _openForm(
                                                    categories: cats,
                                                    subcategories: subs,
                                                    existing: s,
                                                  );
                                                }
                                                if (v == 'availability') {
                                                  _toggleFlags(
                                                    s.id,
                                                    available: !s.available,
                                                  );
                                                }
                                                if (v == 'delete') _delete(s);
                                              },
                                              itemBuilder: (context) => [
                                                const PopupMenuItem(
                                                  value: 'edit',
                                                  child: Text('Edit'),
                                                ),
                                                PopupMenuItem(
                                                  value: 'availability',
                                                  child: Text(
                                                    s.available
                                                        ? 'Mark Unavailable'
                                                        : 'Mark Available',
                                                  ),
                                                ),
                                                const PopupMenuItem(
                                                  value: 'delete',
                                                  child: Text('Delete'),
                                                ),
                                              ],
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
          },
        );
      },
    );
  }
}
