import 'package:flutter/material.dart';

import '../../models/salon_settings_model.dart';
import '../../models/service_models.dart';
import '../../services/category_repository.dart';
import '../../services/salon_settings_repository.dart';
import '../../theme/heer_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HeerColors.warmCream,
      appBar: AppBar(
        backgroundColor: HeerColors.warmCream,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'About Us',
          style: TextStyle(
            color: HeerColors.darkMocha,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: HeerColors.darkMocha),
      ),
      body: StreamBuilder<SalonSettings>(
        stream: SalonSettingsRepository.instance.streamSettings(),
        builder: (context, setSnap) {
          final settings = setSnap.data ?? const SalonSettings();
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    'assets/images/salon_lounge.jpg',
                    height: 190,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 25),
                Text(
                  settings.salonName.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: HeerColors.darkMocha,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  settings.tagline,
                  style: const TextStyle(
                    color: HeerColors.elegantGold,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  width: 75,
                  height: 2,
                  color: HeerColors.elegantGold,
                ),
                const SizedBox(height: 25),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Who We Are',
                    style: TextStyle(
                      color: HeerColors.darkMocha,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  settings.description.isNotEmpty
                      ? settings.description
                      : '${settings.salonName} is dedicated to enhancing your natural beauty in a comfortable, welcoming, and professional environment.',
                  style: const TextStyle(
                    color: HeerColors.darkMocha,
                    fontSize: 14,
                    height: 1.7,
                  ),
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 25),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'What We Offer',
                    style: TextStyle(
                      color: HeerColors.darkMocha,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                StreamBuilder<List<ServiceCategoryModel>>(
                  stream: CategoryRepository.instance.streamCategories(
                    activeOnly: true,
                  ),
                  builder: (context, catSnap) {
                    final cats = catSnap.data ?? const [];
                    if (cats.isEmpty) {
                      return const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Service categories are configured by the salon Owner.',
                          style: TextStyle(color: HeerColors.mutedBrown),
                        ),
                      );
                    }
                    return Column(
                      children: cats
                          .map((c) => serviceItem(c.name))
                          .toList(),
                    );
                  },
                ),
                const SizedBox(height: 25),
                Text(
                  'Thank you for choosing ${settings.salonName}!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: HeerColors.darkMocha,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 25),
              ],
            ),
          );
        },
      ),
    );
  }

  static Widget serviceItem(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: HeerColors.elegantGold,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(color: HeerColors.darkMocha, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
