import 'package:flutter/material.dart';

import '../../models/service_models.dart';
import '../../services/category_repository.dart';
import '../../services/customer_repository.dart';
import '../../services/service_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';
import '../appointment/book_appointment.dart';
import 'service_detail.dart';

/// Displays active subcategories and services under a Main Category from Firestore.
class CategoryServicesScreen extends StatefulWidget {
  final String? categoryId;
  final String categoryName;
  final String? subtitle;

  const CategoryServicesScreen({
    super.key,
    this.categoryId,
    required this.categoryName,
    this.subtitle,
  });

  @override
  State<CategoryServicesScreen> createState() => _CategoryServicesScreenState();
}

class _CategoryServicesScreenState extends State<CategoryServicesScreen> {
  String _selectedSubcategoryId = 'All';

  static const Color cream = HeerColors.warmCream;
  static const Color blushPink = HeerColors.dustyRose;
  static const Color mocha = HeerColors.darkMocha;
  static const Color golden = HeerColors.elegantGold;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: Text(
          widget.categoryName,
          style: const TextStyle(color: mocha, fontWeight: FontWeight.bold),
        ),
        backgroundColor: cream,
        foregroundColor: mocha,
        elevation: 0,
      ),
      body: StreamBuilder<List<ServiceCategoryModel>>(
        stream: CategoryRepository.instance.streamCategories(activeOnly: true),
        builder: (context, catSnap) {
          final cats = catSnap.data ?? const [];
          final cat = cats
                  .where((c) =>
                      (widget.categoryId != null &&
                          c.id == widget.categoryId) ||
                      c.name.toLowerCase() ==
                          widget.categoryName.toLowerCase())
                  .firstOrNull;
          final resolvedCatId = cat?.id ?? widget.categoryId ?? '';
          final desc = widget.subtitle?.isNotEmpty == true
              ? widget.subtitle!
              : (cat?.description.isNotEmpty == true
                  ? cat!.description
                  : 'Explore services under ${widget.categoryName}.');

          return StreamBuilder<List<ServiceSubcategoryModel>>(
            stream: CategoryRepository.instance.streamSubcategories(
              categoryId: resolvedCatId,
              activeOnly: true,
            ),
            builder: (context, subSnap) {
              final subs = subSnap.data ?? const [];
              if (_selectedSubcategoryId != 'All' &&
                  !subs.any((s) => s.id == _selectedSubcategoryId)) {
                _selectedSubcategoryId = 'All';
              }

              return StreamBuilder<List<ServiceItemModel>>(
                stream: ServiceRepository.instance.streamServices(
                  categoryId: resolvedCatId,
                  activeOnly: true,
                ),
                builder: (context, svcSnap) {
                  if (svcSnap.connectionState == ConnectionState.waiting &&
                      !svcSnap.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(color: blushPink),
                    );
                  }

                  final allServices = svcSnap.data ?? const [];
                  final filtered = _selectedSubcategoryId == 'All'
                      ? allServices
                      : allServices
                          .where(
                            (s) => s.subcategoryId == _selectedSubcategoryId,
                          )
                          .toList();

                  if (allServices.isEmpty && subs.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.spa_outlined,
                              size: 54,
                              color: blushPink,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No services added yet in ${widget.categoryName}.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: mocha,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      Text(
                        desc,
                        style: TextStyle(
                          color: mocha.withValues(alpha: 0.78),
                          fontSize: 13.5,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${filtered.length} service(s)',
                        style: const TextStyle(
                          color: golden,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (subs.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 40,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: const Text('All'),
                                  selected: _selectedSubcategoryId == 'All',
                                  selectedColor: blushPink,
                                  backgroundColor: Colors.white,
                                  labelStyle: TextStyle(
                                    color: _selectedSubcategoryId == 'All'
                                        ? Colors.white
                                        : mocha,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  onSelected: (_) => setState(
                                    () => _selectedSubcategoryId = 'All',
                                  ),
                                ),
                              ),
                              for (final sub in subs)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(sub.name),
                                    selected:
                                        _selectedSubcategoryId == sub.id,
                                    selectedColor: blushPink,
                                    backgroundColor: Colors.white,
                                    labelStyle: TextStyle(
                                      color: _selectedSubcategoryId == sub.id
                                          ? Colors.white
                                          : mocha,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    onSelected: (_) => setState(
                                      () => _selectedSubcategoryId = sub.id,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      if (filtered.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: HeerColors.softBeige),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.spa_outlined,
                                size: 42,
                                color: blushPink,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _selectedSubcategoryId == 'All'
                                    ? 'No services have been added to ${widget.categoryName} yet.'
                                    : 'No services in this subcategory yet.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: mocha,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        for (final service in filtered)
                          _ServiceCard(service: service),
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

class _ServiceCard extends StatelessWidget {
  final ServiceItemModel service;

  const _ServiceCard({required this.service});

  @override
  Widget build(BuildContext context) {
    final isConfigured = service.isConfigured;
    final priceText = service.price > 0
        ? HeerFormatters.formatPrice(service.price)
        : 'Price pending';
    final durationText = service.durationMinutes > 0
        ? HeerFormatters.durationText(service.durationMinutes)
        : 'Duration pending';
    final available = service.available;
    final canBook = available && isConfigured;

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 1.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: HeerColors.softBeige),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Opacity(
                opacity: available ? 1 : 0.65,
                child: HeerImage(
                  service.imageUrl,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: available
                        ? HeerColors.success
                        : HeerColors.darkMocha.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    available ? 'Available' : 'Unavailable',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: StreamBuilder<List<String>>(
                  stream:
                      CustomerRepository.instance.streamCurrentUserFavourites(),
                  builder: (context, favSnap) {
                    final favs = favSnap.data ?? const [];
                    final isFav = favs.contains(service.name);
                    return Material(
                      color: Colors.white.withValues(alpha: 0.92),
                      shape: const CircleBorder(),
                      child: IconButton(
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: HeerColors.dustyRose,
                          size: 20,
                        ),
                        onPressed: () => CustomerRepository.instance
                            .toggleFavouriteService(service.name),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.subcategoryName,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: HeerColors.elegantGold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  service.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: HeerColors.darkMocha,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  service.description,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: HeerColors.darkMocha.withValues(alpha: 0.82),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      priceText,
                      style: const TextStyle(
                        color: HeerColors.darkMocha,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_outlined,
                          size: 16,
                          color: HeerColors.elegantGold,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          durationText,
                          style: const TextStyle(
                            color: HeerColors.mutedBrown,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ServiceDetailScreen(
                              serviceId: service.id,
                              serviceName: service.name,
                              categoryId: service.categoryId,
                              category: service.categoryName,
                              subcategory: service.subcategoryName,
                              description: service.description,
                              price: priceText,
                              priceValue: service.price,
                              duration: durationText,
                              durationMinutes: service.durationMinutes,
                              image: service.imageUrl,
                              isAvailable: available,
                            ),
                          ),
                        ),
                        style: HeerButtons.outlined(height: 44, radius: 10),
                        child: const Text('Details'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: canBook
                            ? () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BookAppointmentScreen(
                                      serviceId: service.id,
                                      serviceName: service.name,
                                      categoryId: service.categoryId,
                                      serviceCategory: service.categoryName,
                                      serviceSubcategory:
                                          service.subcategoryName,
                                      price: service.price,
                                      durationMinutes: service.durationMinutes,
                                      image: service.imageUrl,
                                    ),
                                  ),
                                )
                            : null,
                        style: HeerButtons.primary(height: 44, radius: 10),
                        child: Text(
                          !available
                              ? 'Unavailable'
                              : (!isConfigured ? 'Price Pending' : 'Book Now'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
