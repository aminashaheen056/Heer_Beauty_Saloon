import 'package:flutter/material.dart';

import '../../models/service_models.dart';
import '../../services/category_repository.dart';
import '../../services/service_repository.dart';
import '../admin_theme.dart';

/// Explicit Owner-triggered assistant to create categories, subcategories,
/// and services from the approved catalog structure with Owner-entered prices.
/// Never runs automatically; only creates what the Owner explicitly selects.
class ApprovedCatalogAssistantScreen extends StatefulWidget {
  const ApprovedCatalogAssistantScreen({super.key});

  @override
  State<ApprovedCatalogAssistantScreen> createState() =>
      _ApprovedCatalogAssistantScreenState();
}

class _ApprovedCatalogAssistantScreenState
    extends State<ApprovedCatalogAssistantScreen> {
  final Set<String> _selectedServiceKeys = {};
  final Map<String, TextEditingController> _priceControllers = {};
  final Map<String, TextEditingController> _durationControllers = {};
  bool _saving = false;

  String _key(String cat, String sub, String svc) => '$cat::$sub::$svc';

  TextEditingController _priceCtrl(String key) {
    return _priceControllers.putIfAbsent(key, () => TextEditingController());
  }

  TextEditingController _durCtrl(String key, int defaultMin) {
    return _durationControllers.putIfAbsent(
      key,
      () => TextEditingController(text: '$defaultMin'),
    );
  }

  @override
  void dispose() {
    for (final c in _priceControllers.values) {
      c.dispose();
    }
    for (final c in _durationControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _createCategoryAndSubcategories(
    ApprovedCategoryTemplate catTpl,
    List<ServiceCategoryModel> existingCats,
    List<ServiceSubcategoryModel> existingSubs,
  ) async {
    setState(() => _saving = true);
    try {
      ServiceCategoryModel? cat = existingCats
          .where((c) => c.name.toLowerCase() == catTpl.name.toLowerCase())
          .firstOrNull;
      if (cat == null) {
        final res = await CategoryRepository.instance.saveCategory(
          ServiceCategoryModel(
            id: '',
            name: catTpl.name,
            description: catTpl.description,
            imageUrl: catTpl.suggestedImage,
          ),
        );
        if (!res.success || res.data == null) {
          if (mounted) {
            AdminUi.snack(
              context,
              res.errorMessage ?? 'Could not create category.',
              isError: true,
            );
          }
          return;
        }
        cat = res.data!;
      }

      for (final subTpl in catTpl.subcategories) {
        final exists = existingSubs.any((s) =>
            s.categoryId == cat!.id &&
            s.name.toLowerCase() == subTpl.name.toLowerCase());
        if (!exists) {
          await CategoryRepository.instance.saveSubcategory(
            ServiceSubcategoryModel(
              id: '',
              categoryId: cat.id,
              categoryName: cat.name,
              name: subTpl.name,
              description: subTpl.description,
              imageUrl: subTpl.suggestedImage,
            ),
          );
        }
      }

      if (mounted) {
        AdminUi.snack(
          context,
          'Created "${catTpl.name}" and its subcategories.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _createSelectedServices(
    List<ServiceCategoryModel> existingCats,
    List<ServiceSubcategoryModel> existingSubs,
    List<ServiceItemModel> existingServices,
  ) async {
    if (_selectedServiceKeys.isEmpty) {
      AdminUi.snack(
        context,
        'Select at least one service to create.',
        isError: true,
      );
      return;
    }

    for (final key in _selectedServiceKeys) {
      final p = int.tryParse(_priceCtrl(key).text.trim());
      final d = int.tryParse(_durationControllers[key]?.text.trim() ?? '');
      if (p == null || p <= 0 || d == null || d <= 0) {
        final svcName = key.split('::').last;
        AdminUi.snack(
          context,
          'Enter a valid positive price and duration for "$svcName".',
          isError: true,
        );
        return;
      }
    }

    setState(() => _saving = true);
    var createdCount = 0;

    try {
      final catCache = <String, ServiceCategoryModel>{
        for (final c in existingCats) c.name.toLowerCase(): c,
      };
      final subCache = <String, ServiceSubcategoryModel>{
        for (final s in existingSubs)
          '${s.categoryId}::${s.name.toLowerCase()}': s,
      };

      for (final catTpl in ApprovedServiceCatalog.categories) {
        for (final subTpl in catTpl.subcategories) {
          for (final svcTpl in subTpl.services) {
            final key = _key(catTpl.name, subTpl.name, svcTpl.name);
            if (!_selectedServiceKeys.contains(key)) continue;

            var cat = catCache[catTpl.name.toLowerCase()];
            if (cat == null) {
              final res = await CategoryRepository.instance.saveCategory(
                ServiceCategoryModel(
                  id: '',
                  name: catTpl.name,
                  description: catTpl.description,
                  imageUrl: catTpl.suggestedImage,
                ),
              );
              if (!res.success || res.data == null) continue;
              cat = res.data!;
              catCache[catTpl.name.toLowerCase()] = cat;
            }

            final subKey = '${cat.id}::${subTpl.name.toLowerCase()}';
            var sub = subCache[subKey];
            if (sub == null) {
              final res = await CategoryRepository.instance.saveSubcategory(
                ServiceSubcategoryModel(
                  id: '',
                  categoryId: cat.id,
                  categoryName: cat.name,
                  name: subTpl.name,
                  description: subTpl.description,
                  imageUrl: subTpl.suggestedImage,
                ),
              );
              if (!res.success || res.data == null) continue;
              sub = res.data!;
              subCache[subKey] = sub;
            }

            final alreadyExists = existingServices.any((s) =>
                s.categoryId == cat!.id &&
                s.name.toLowerCase() == svcTpl.name.toLowerCase());
            if (alreadyExists) continue;

            final price = int.parse(_priceCtrl(key).text.trim());
            final duration =
                int.parse(_durationControllers[key]!.text.trim());

            final res = await ServiceRepository.instance.saveService(
              ServiceItemModel(
                id: '',
                categoryId: cat.id,
                categoryName: cat.name,
                subcategoryId: sub.id,
                subcategoryName: sub.name,
                name: svcTpl.name,
                description: svcTpl.description,
                price: price,
                durationMinutes: duration,
                imageUrl: svcTpl.suggestedImage,
              ),
            );
            if (res.success) createdCount++;
          }
        }
      }

      if (mounted) {
        setState(() => _selectedServiceKeys.clear());
        AdminUi.snack(
          context,
          createdCount == 0
              ? 'Selected services already exist in your catalog.'
              : 'Created $createdCount service(s) in Firestore.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar('Approved Service Catalog Setup'),
      body: StreamBuilder<List<ServiceCategoryModel>>(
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
                  final svcs = svcSnap.data ?? const [];
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: AdminUi.card(
                          margin: EdgeInsets.zero,
                          child: Row(
                            children: [
                              const Icon(
                                Icons.verified_outlined,
                                color: AdminColors.golden,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Select approved categories, subcategories, and services to add with your own prices & durations.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: AdminColors.mocha
                                        .withValues(alpha: 0.8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                          itemCount: ApprovedServiceCatalog.categories.length,
                          itemBuilder: (context, i) {
                            final catTpl =
                                ApprovedServiceCatalog.categories[i];
                            final catExists = cats.any((c) =>
                                c.name.toLowerCase() ==
                                catTpl.name.toLowerCase());
                            return AdminUi.card(
                              padding: EdgeInsets.zero,
                              child: ExpansionTile(
                                leading: AdminUi.thumb(
                                  catTpl.suggestedImage,
                                  size: 44,
                                  radius: 10,
                                ),
                                title: Text(
                                  catTpl.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AdminColors.mocha,
                                  ),
                                ),
                                subtitle: Text(
                                  catExists
                                      ? 'Category exists in Firestore'
                                      : 'Not yet added',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: catExists
                                        ? AdminColors.green
                                        : AdminColors.golden,
                                  ),
                                ),
                                trailing: TextButton(
                                  onPressed: _saving
                                      ? null
                                      : () => _createCategoryAndSubcategories(
                                            catTpl,
                                            cats,
                                            subs,
                                          ),
                                  child: const Text('Add Structure'),
                                ),
                                children: [
                                  for (final subTpl in catTpl.subcategories)
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        14,
                                        4,
                                        14,
                                        12,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            subTpl.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: AdminColors.blushPink,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          if (subTpl.services.isEmpty)
                                            Text(
                                              'Owner-defined only. Add custom services in Manage Services after creating this subcategory.',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: AdminColors.mocha
                                                    .withValues(alpha: 0.7),
                                              ),
                                            ),
                                          for (final svcTpl in subTpl.services)
                                            _buildServiceRow(
                                              catTpl,
                                              subTpl,
                                              svcTpl,
                                              svcs,
                                            ),
                                        ],
                                      ),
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
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: StreamBuilder<List<ServiceCategoryModel>>(
            stream: CategoryRepository.instance.streamCategories(),
            builder: (context, catSnap) =>
                StreamBuilder<List<ServiceSubcategoryModel>>(
              stream: CategoryRepository.instance.streamSubcategories(),
              builder: (context, subSnap) =>
                  StreamBuilder<List<ServiceItemModel>>(
                stream: ServiceRepository.instance.streamServices(),
                builder: (context, svcSnap) => AdminUi.primaryButton(
                  _saving
                      ? 'SAVING...'
                      : 'CREATE SELECTED (${_selectedServiceKeys.length})',
                  _saving
                      ? null
                      : () => _createSelectedServices(
                            catSnap.data ?? const [],
                            subSnap.data ?? const [],
                            svcSnap.data ?? const [],
                          ),
                  icon: Icons.check_circle_outline,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServiceRow(
    ApprovedCategoryTemplate catTpl,
    ApprovedSubcategoryTemplate subTpl,
    ApprovedServiceTemplate svcTpl,
    List<ServiceItemModel> existingServices,
  ) {
    final key = _key(catTpl.name, subTpl.name, svcTpl.name);
    final alreadyAdded = existingServices.any((s) =>
        s.categoryName.toLowerCase() == catTpl.name.toLowerCase() &&
        s.name.toLowerCase() == svcTpl.name.toLowerCase());
    final selected = _selectedServiceKeys.contains(key);
    final priceCtrl = _priceCtrl(key);
    final durCtrl = _durCtrl(key, svcTpl.suggestedDurationMinutes);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AdminColors.cream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? AdminColors.blushPink : AdminColors.softBeige,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Checkbox(
                value: alreadyAdded ? true : selected,
                activeColor: AdminColors.blushPink,
                onChanged: alreadyAdded
                    ? null
                    : (v) => setState(() {
                          if (v == true) {
                            _selectedServiceKeys.add(key);
                          } else {
                            _selectedServiceKeys.remove(key);
                          }
                        }),
              ),
              Expanded(
                child: Text(
                  svcTpl.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: alreadyAdded
                        ? AdminColors.mocha.withValues(alpha: 0.5)
                        : AdminColors.mocha,
                  ),
                ),
              ),
              if (alreadyAdded) AdminUi.statusChip('Added'),
            ],
          ),
          if (selected && !alreadyAdded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: AdminUi.inputDecoration('Price (Rs.)'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: durCtrl,
                      keyboardType: TextInputType.number,
                      decoration: AdminUi.inputDecoration('Minutes'),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
