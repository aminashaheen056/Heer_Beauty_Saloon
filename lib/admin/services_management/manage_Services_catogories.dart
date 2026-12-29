import 'package:flutter/material.dart';

import '../../models/service_models.dart';
import '../../services/catalog_initializer.dart';
import '../../services/category_repository.dart';
import '../../services/service_repository.dart';
import '../admin_theme.dart';
import 'approved_catalog_assistant.dart';
import 'manage_services.dart';

/// Hierarchical management for Main Categories -> Subcategories -> Services.
class ManageServiceCategoriesScreen extends StatefulWidget {
  const ManageServiceCategoriesScreen({super.key});

  @override
  State<ManageServiceCategoriesScreen> createState() =>
      _ManageServiceCategoriesScreenState();
}

class _ManageServiceCategoriesScreenState
    extends State<ManageServiceCategoriesScreen> {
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

  Future<void> _openCategoryForm({ServiceCategoryModel? existing}) async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: existing?.name ?? '');
    final desc = TextEditingController(text: existing?.description ?? '');
    final order = TextEditingController(text: '${existing?.sortOrder ?? 0}');
    String image = existing?.imageUrl ?? AdminAssets.images.first;
    bool active = existing?.active ?? true;

    final ok = await AdminUi.formDialog(
      context,
      title: existing == null ? 'Add Main Category' : 'Edit Main Category',
      formKey: formKey,
      fields: (setState) => Column(
        children: [
          AdminUi.field(
            name,
            'Main category name',
            validator: AdminUi.validateRequired,
          ),
          AdminUi.field(desc, 'Description', maxLines: 2),
          AdminUi.field(
            order,
            'Display order',
            keyboardType: TextInputType.number,
          ),
          AdminImagePicker(
            value: image,
            storageFolder: 'categories',
            onChanged: (v) => setState(() => image = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Category Active',
              style: TextStyle(
                color: AdminColors.mocha,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: const Text(
              'Show this category in the customer app',
              style: TextStyle(fontSize: 12),
            ),
            value: active,
            activeTrackColor: AdminColors.blushPink,
            onChanged: (v) => setState(() => active = v),
          ),
        ],
      ),
    );

    if (!ok) return;
    final res = await CategoryRepository.instance.saveCategory(
      ServiceCategoryModel(
        id: existing?.id ?? '',
        name: name.text.trim(),
        description: desc.text.trim(),
        imageUrl: image,
        active: active,
        sortOrder: int.tryParse(order.text.trim()) ?? 0,
      ),
      previousName: existing?.name,
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? (existing == null ? 'Main category created' : 'Main category updated')
          : (res.errorMessage ?? 'Save failed'),
      isError: !res.success,
    );
  }

  Future<void> _openSubcategoryForm({
    required List<ServiceCategoryModel> categories,
    ServiceCategoryModel? parentCategory,
    ServiceSubcategoryModel? existing,
  }) async {
    if (categories.isEmpty) {
      AdminUi.snack(
        context,
        'Create a main category first.',
        isError: true,
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: existing?.name ?? '');
    final desc = TextEditingController(text: existing?.description ?? '');
    String catId = existing?.categoryId ??
        parentCategory?.id ??
        categories.first.id;
    if (!categories.any((c) => c.id == catId)) {
      catId = categories.first.id;
    }
    String image = existing?.imageUrl ?? AdminAssets.images.first;
    bool active = existing?.active ?? true;

    final ok = await AdminUi.formDialog(
      context,
      title: existing == null ? 'Add Subcategory' : 'Edit Subcategory',
      formKey: formKey,
      fields: (setState) => Column(
        children: [
          AdminUi.dropdown<String>(
            value: catId,
            items: categories.map((c) => c.id).toList(),
            label: 'Main Category',
            itemLabel: (id) =>
                categories.firstWhere((c) => c.id == id).name,
            onChanged: (v) => setState(() => catId = v ?? catId),
          ),
          AdminUi.field(
            name,
            'Subcategory name',
            validator: AdminUi.validateRequired,
          ),
          AdminUi.field(desc, 'Description', maxLines: 2),
          AdminImagePicker(
            value: image,
            storageFolder: 'subcategories',
            onChanged: (v) => setState(() => image = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Subcategory Active',
              style: TextStyle(
                color: AdminColors.mocha,
                fontWeight: FontWeight.w600,
              ),
            ),
            value: active,
            activeTrackColor: AdminColors.blushPink,
            onChanged: (v) => setState(() => active = v),
          ),
        ],
      ),
    );

    if (!ok) return;
    final parent = categories.firstWhere((c) => c.id == catId);
    final res = await CategoryRepository.instance.saveSubcategory(
      ServiceSubcategoryModel(
        id: existing?.id ?? '',
        categoryId: parent.id,
        categoryName: parent.name,
        name: name.text.trim(),
        description: desc.text.trim(),
        imageUrl: image,
        active: active,
      ),
      previousName: existing?.name,
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? (existing == null ? 'Subcategory created' : 'Subcategory updated')
          : (res.errorMessage ?? 'Save failed'),
      isError: !res.success,
    );
  }

  Future<void> _deleteCategory(ServiceCategoryModel c) async {
    final ok = await AdminUi.confirm(
      context,
      title: 'Delete main category?',
      message: '"${c.name}" will be removed permanently.',
      confirmText: 'Delete',
      danger: true,
    );
    if (!ok) return;
    final res = await CategoryRepository.instance.deleteCategory(c);
    if (!mounted) return;
    if (!res.success) {
      AdminUi.snack(
        context,
        res.errorMessage ?? 'Could not delete category',
        isError: true,
      );
    }
  }

  Future<void> _deleteSubcategory(ServiceSubcategoryModel s) async {
    final ok = await AdminUi.confirm(
      context,
      title: 'Delete subcategory?',
      message: '"${s.name}" will be removed permanently.',
      confirmText: 'Delete',
      danger: true,
    );
    if (!ok) return;
    final res = await CategoryRepository.instance.deleteSubcategory(s);
    if (!mounted) return;
    if (!res.success) {
      AdminUi.snack(
        context,
        res.errorMessage ?? 'Could not delete subcategory',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar(
        'Categories & Subcategories',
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
            onPressed: _initializingCatalog ? null : _initializeCatalog,
          ),
          IconButton(
            tooltip: 'Approved Catalog Assistant',
            icon: const Icon(Icons.auto_awesome_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ApprovedCatalogAssistantScreen(),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Manage Services',
            icon: const Icon(Icons.spa_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ManageServicesScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: AdminUi.fab(
        'Add Category',
        Icons.add,
        () => _openCategoryForm(),
      ),
      body: StreamBuilder<List<ServiceCategoryModel>>(
        stream: CategoryRepository.instance.streamCategories(),
        builder: (context, catSnap) {
          if (catSnap.connectionState == ConnectionState.waiting &&
              !catSnap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AdminColors.blushPink),
            );
          }
          final cats = catSnap.data ?? const [];
          return StreamBuilder<List<ServiceSubcategoryModel>>(
            stream: CategoryRepository.instance.streamSubcategories(),
            builder: (context, subSnap) {
              final subs = subSnap.data ?? const [];
              return StreamBuilder<List<ServiceItemModel>>(
                stream: ServiceRepository.instance.streamServices(),
                builder: (context, svcSnap) {
                  final svcs = svcSnap.data ?? const [];

                  if (cats.isEmpty) {
                    return AdminUi.emptyState(
                      'No service categories added yet',
                      subtitle:
                          'Initialize the 7 approved salon categories or add them manually.',
                      icon: Icons.category_outlined,
                      action: ElevatedButton.icon(
                        onPressed:
                            _initializingCatalog ? null : _initializeCatalog,
                        icon: const Icon(Icons.playlist_add_check_outlined),
                        label: Text(
                          _initializingCatalog
                              ? 'Initializing...'
                              : 'Initialize Initial Catalogue',
                        ),
                      ),
                    );
                  }

                  final q = _query.trim().toLowerCase();
                  final filteredCats = q.isEmpty
                      ? cats
                      : cats.where((c) {
                          if (c.name.toLowerCase().contains(q) ||
                              c.description.toLowerCase().contains(q)) {
                            return true;
                          }
                          return subs.any((s) =>
                              s.categoryId == c.id &&
                              s.name.toLowerCase().contains(q));
                        }).toList();

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                        child: AdminUi.searchBar(
                          'Search categories or subcategories',
                          (v) => setState(() => _query = v),
                        ),
                      ),
                      Expanded(
                        child: filteredCats.isEmpty
                            ? AdminUi.emptyState(
                                'No categories match "$_query"',
                                icon: Icons.search_off,
                              )
                            : ListView.builder(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 8, 16, 96),
                                itemCount: filteredCats.length,
                                itemBuilder: (context, i) {
                                  final c = filteredCats[i];
                      final childSubs =
                          subs.where((s) => s.categoryId == c.id).toList();
                      final svcCount =
                          svcs.where((s) => s.categoryId == c.id).length;

                      return AdminUi.card(
                        padding: EdgeInsets.zero,
                        child: ExpansionTile(
                          leading: Opacity(
                            opacity: c.active ? 1 : 0.5,
                            child: AdminUi.thumb(c.imageUrl, size: 50),
                          ),
                          title: Text(
                            c.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AdminColors.mocha,
                            ),
                          ),
                          subtitle: Text(
                            '${childSubs.length} subcategory(ies) • $svcCount service(s)',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AdminColors.golden,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Switch(
                                value: c.active,
                                activeTrackColor: AdminColors.blushPink,
                                onChanged: (v) => CategoryRepository.instance
                                    .saveCategory(c.copyWith(active: v)),
                              ),
                              PopupMenuButton<String>(
                                icon: const Icon(
                                  Icons.more_vert,
                                  color: AdminColors.mocha,
                                ),
                                onSelected: (v) {
                                  if (v == 'edit') {
                                    _openCategoryForm(existing: c);
                                  }
                                  if (v == 'add_sub') {
                                    _openSubcategoryForm(
                                      categories: cats,
                                      parentCategory: c,
                                    );
                                  }
                                  if (v == 'delete') _deleteCategory(c);
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'add_sub',
                                    child: Text('Add Subcategory'),
                                  ),
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Edit Category'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete Category'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          children: [
                            if (c.description.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  10,
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    c.description,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: AdminColors.mocha
                                          .withValues(alpha: 0.75),
                                    ),
                                  ),
                                ),
                              ),
                            if (childSubs.isEmpty)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  14,
                                ),
                                child: Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'No subcategories yet.',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: AdminColors.mutedBrown,
                                        ),
                                      ),
                                    ),
                                    AdminUi.smallButton(
                                      'Add Subcategory',
                                      () => _openSubcategoryForm(
                                        categories: cats,
                                        parentCategory: c,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else ...[
                              for (final sub in childSubs)
                                ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  leading: AdminUi.thumb(
                                    sub.imageUrl,
                                    size: 40,
                                    radius: 8,
                                  ),
                                  title: Text(
                                    sub.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AdminColors.mocha,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${svcs.where((s) => s.subcategoryId == sub.id).length} service(s)',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AdminColors.golden,
                                    ),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Switch(
                                        value: sub.active,
                                        activeTrackColor: AdminColors.blushPink,
                                        onChanged: (v) => CategoryRepository
                                            .instance
                                            .saveSubcategory(
                                          sub.copyWith(active: v),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 19,
                                        ),
                                        onPressed: () => _openSubcategoryForm(
                                          categories: cats,
                                          existing: sub,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 19,
                                          color: AdminColors.red,
                                        ),
                                        onPressed: () =>
                                            _deleteSubcategory(sub),
                                      ),
                                    ],
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  4,
                                  16,
                                  12,
                                ),
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: AdminUi.smallButton(
                                    '+ Add Subcategory',
                                    () => _openSubcategoryForm(
                                      categories: cats,
                                      parentCategory: c,
                                    ),
                                    outlined: true,
                                    color: AdminColors.mocha,
                                  ),
                                ),
                              ),
                            ],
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
          );
        },
      ),
    );
  }
}
