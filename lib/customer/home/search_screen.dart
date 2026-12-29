import 'package:flutter/material.dart';

import '../../models/service_models.dart';
import '../../services/service_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';
import '../appointment/book_appointment.dart';
import '../services/service_detail.dart';

class SearchServiceScreen extends StatefulWidget {
  final List<Map<String, dynamic>>? services;

  const SearchServiceScreen({super.key, this.services});

  @override
  State<SearchServiceScreen> createState() => _SearchServiceScreenState();
}

class _SearchServiceScreenState extends State<SearchServiceScreen> {
  static const Color cream = HeerColors.warmCream;
  static const Color gold = HeerColors.elegantGold;
  static const Color blushPink = HeerColors.dustyRose;
  static const Color mocha = HeerColors.darkMocha;

  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: mocha),
        ),
        title: const Text(
          'Search Services',
          style: TextStyle(
            color: mocha,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: TextField(
              controller: searchController,
              onChanged: (value) => setState(() => searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search beauty services, categories...',
                hintStyle: TextStyle(
                  color: mocha.withValues(alpha: 0.55),
                  fontSize: 14,
                ),
                prefixIcon: const Icon(Icons.search, color: gold),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          searchController.clear();
                          setState(() => searchQuery = '');
                        },
                        icon: const Icon(Icons.close, color: mocha),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: HeerColors.softBeige),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: gold, width: 1.5),
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ServiceItemModel>>(
              stream: ServiceRepository.instance.streamServices(activeOnly: true),
              builder: (context, snap) {
                final all = snap.data ?? const [];
                final q = searchQuery.trim().toLowerCase();
                final filtered = q.isEmpty
                    ? <ServiceItemModel>[]
                    : all.where((s) {
                        return s.name.toLowerCase().contains(q) ||
                            s.categoryName.toLowerCase().contains(q) ||
                            s.subcategoryName.toLowerCase().contains(q);
                      }).toList();

                if (q.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(25),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: 80,
                            color: blushPink,
                          ),
                          SizedBox(height: 18),
                          Text(
                            'Find Your Perfect Service',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: mocha,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Search for your favourite beauty services.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: mocha),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (filtered.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(25),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off, size: 75, color: blushPink),
                          SizedBox(height: 18),
                          Text(
                            'No Services Found!',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: mocha,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Try searching with another service name.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: mocha),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) =>
                      _buildServiceCard(filtered[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(ServiceItemModel service) {
    final priceText = HeerFormatters.formatPrice(service.price);
    final duration = HeerFormatters.durationText(service.durationMinutes);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.push(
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
            duration: duration,
            durationMinutes: service.durationMinutes,
            image: service.imageUrl,
            isAvailable: service.available,
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: HeerColors.softBeige),
          boxShadow: [
            BoxShadow(
              color: mocha.withValues(alpha: 0.06),
              blurRadius: 7,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: HeerImage(
                service.imageUrl,
                width: 68,
                height: 68,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: mocha,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${service.categoryName} › ${service.subcategoryName}',
                    style: TextStyle(
                      fontSize: 12,
                      color: mocha.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        priceText,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: gold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '• $duration',
                        style: TextStyle(
                          fontSize: 12,
                          color: mocha.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (service.available)
              IconButton(
                tooltip: 'Book',
                icon: const Icon(
                  Icons.calendar_today_outlined,
                  size: 19,
                  color: mocha,
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookAppointmentScreen(
                      serviceId: service.id,
                      serviceName: service.name,
                      categoryId: service.categoryId,
                      serviceCategory: service.categoryName,
                      serviceSubcategory: service.subcategoryName,
                      price: service.price,
                      durationMinutes: service.durationMinutes,
                      image: service.imageUrl,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
