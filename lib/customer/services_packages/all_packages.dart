import 'package:flutter/material.dart';

import '../../models/package_model.dart';
import '../../services/package_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';
import 'services_package_details_booking.dart';

class AllPackagesScreen extends StatelessWidget {
  const AllPackagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HeerColors.warmCream,
      appBar: AppBar(
        title: const Text(
          'Beauty Packages & Memberships',
          style: TextStyle(
            color: HeerColors.darkMocha,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: HeerColors.warmCream,
        elevation: 0,
        iconTheme: const IconThemeData(color: HeerColors.darkMocha),
        centerTitle: true,
      ),
      body: StreamBuilder<List<PackageModel>>(
        stream: PackageRepository.instance.streamPackages(activeOnly: true),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting &&
              !snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: HeerColors.dustyRose),
            );
          }

          final packages = snap.data ?? const [];
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Explore Our Packages',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: HeerColors.darkMocha,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Choose a beauty package or membership curated by the salon.',
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                ),
                const SizedBox(height: 20),
                if (packages.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: HeerColors.softBeige),
                    ),
                    child: const Text(
                      'No packages available yet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: HeerColors.darkMocha),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: packages.length,
                    itemBuilder: (context, index) {
                      final pkg = packages[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  HeerColors.darkMocha.withValues(alpha: 0.10),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(18),
                              ),
                              child: HeerImage(
                                pkg.imageUrl,
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pkg.isMembership
                                        ? '${pkg.name} (Membership)'
                                        : pkg.name,
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                      color: HeerColors.darkMocha,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    pkg.description,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        HeerFormatters.formatPrice(pkg.price),
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: HeerColors.darkMocha,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.access_time,
                                            size: 16,
                                            color: HeerColors.elegantGold,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            '${pkg.validityDays} Days',
                                            style: const TextStyle(
                                              color: Colors.black54,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 15),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              PackageDetailsBookingScreen(
                                            package: pkg,
                                          ),
                                        ),
                                      ),
                                      style: HeerButtons.primary(
                                        height: 46,
                                        radius: 12,
                                      ),
                                      child: const Text('View Details'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
