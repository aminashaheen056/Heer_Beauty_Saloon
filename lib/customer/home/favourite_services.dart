import 'package:flutter/material.dart';

import '../../models/service_models.dart';
import '../../services/customer_repository.dart';
import '../../services/service_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';
import '../appointment/book_appointment.dart';

class FavouriteServicesScreen extends StatelessWidget {
  final List<Map<String, dynamic>>? services;

  const FavouriteServicesScreen({super.key, this.services});

  static const Color cream = HeerColors.warmCream;
  static const Color gold = HeerColors.elegantGold;
  static const Color blushPink = HeerColors.dustyRose;
  static const Color mocha = HeerColors.darkMocha;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: mocha),
        title: const Text(
          'My Favourites',
          style: TextStyle(
            color: mocha,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<List<String>>(
        stream: CustomerRepository.instance.streamCurrentUserFavourites(),
        builder: (context, favSnap) {
          final favNames = favSnap.data ?? const [];
          return StreamBuilder<List<ServiceItemModel>>(
            stream: ServiceRepository.instance.streamServices(activeOnly: true),
            builder: (context, svcSnap) {
              final allServices = svcSnap.data ?? const [];
              final favList = allServices
                  .where((s) => favNames.contains(s.name))
                  .toList();

              if (favList.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(25),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.favorite_border,
                          size: 85,
                          color: blushPink,
                        ),
                        SizedBox(height: 20),
                        Text(
                          'No Favourites Yet!',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: mocha,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Tap the heart icon on any beauty service to save it here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: mocha),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(18),
                itemCount: favList.length,
                itemBuilder: (context, index) {
                  final service = favList[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.push(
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
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: HeerColors.softBeige),
                        boxShadow: [
                          BoxShadow(
                            color: mocha.withValues(alpha: 0.07),
                            blurRadius: 8,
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
                              width: 65,
                              height: 65,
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
                                const SizedBox(height: 5),
                                Text(
                                  '${service.categoryName} › ${service.subcategoryName}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: mocha.withValues(alpha: 0.7),
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  HeerFormatters.formatPrice(service.price),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: gold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  HeerFormatters.durationText(
                                    service.durationMinutes,
                                  ),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: mocha.withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => CustomerRepository.instance
                                .toggleFavouriteService(service.name),
                            icon: const Icon(
                              Icons.favorite,
                              color: HeerColors.dustyRose,
                              size: 27,
                            ),
                          ),
                        ],
                      ),
                    ),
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
