import 'package:flutter/material.dart';

import '../../models/package_model.dart';
import '../../services/auth_service.dart';
import '../../services/package_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';

class PurchasedPackagesScreen extends StatefulWidget {
  const PurchasedPackagesScreen({super.key});

  @override
  State<PurchasedPackagesScreen> createState() =>
      _PurchasedPackagesScreenState();
}

class _PurchasedPackagesScreenState extends State<PurchasedPackagesScreen> {
  String selectedFilter = 'All';

  Color getStatusColor(String status) {
    switch (status) {
      case 'Active':
        return HeerColors.success;
      case 'Expired':
      case 'Cancelled':
        return HeerColors.destructive;
      case 'Completed':
        return HeerColors.elegantGold;
      default:
        return HeerColors.darkMocha;
    }
  }

  Widget buildPackageCard(PurchasedPackageModel pkg) {
    final status = pkg.currentStatus;
    final remaining = pkg.remainingServices;
    final total = pkg.totalServices;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: HeerColors.darkMocha.withValues(alpha: 0.08),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: HeerImage(
                  pkg.imageUrl,
                  width: 95,
                  height: 95,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pkg.packageName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: HeerColors.darkMocha,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      HeerFormatters.formatPrice(pkg.price),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: HeerColors.darkMocha,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: getStatusColor(status).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: getStatusColor(status),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Purchase Date',
                style: TextStyle(color: Colors.black54, fontSize: 13),
              ),
              Text(
                HeerFormatters.longDate(pkg.purchaseDate),
                style: const TextStyle(
                  color: HeerColors.darkMocha,
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Expiry Date',
                style: TextStyle(color: Colors.black54, fontSize: 13),
              ),
              Text(
                HeerFormatters.longDate(pkg.expiryDate),
                style: const TextStyle(
                  color: HeerColors.darkMocha,
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Remaining Services',
                style: TextStyle(
                  color: HeerColors.darkMocha,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '$remaining / $total',
                style: const TextStyle(
                  color: HeerColors.darkMocha,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : remaining / total,
              minHeight: 7,
              backgroundColor: HeerColors.dustyRose.withValues(alpha: 0.25),
              color: HeerColors.dustyRose,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.uid;

    return Scaffold(
      backgroundColor: HeerColors.warmCream,
      appBar: AppBar(
        title: const Text(
          'My Packages',
          style: TextStyle(
            color: HeerColors.darkMocha,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: HeerColors.warmCream,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: HeerColors.darkMocha),
      ),
      body: StreamBuilder<List<PurchasedPackageModel>>(
        stream: PackageRepository.instance.streamCustomerPurchasedPackages(uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting &&
              !snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: HeerColors.dustyRose),
            );
          }

          final all = snap.data ?? const [];
          final filtered = selectedFilter == 'All'
              ? all
              : all.where((p) => p.currentStatus == selectedFilter).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'My Package History',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: HeerColors.darkMocha,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'View your purchased packages and their usage.',
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                ),
                const SizedBox(height: 20),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Active', 'Completed', 'Expired'].map((f) {
                      final isSelected = selectedFilter == f;
                      return Padding(
                        padding: const EdgeInsets.only(right: 9),
                        child: ChoiceChip(
                          label: Text(f),
                          selected: isSelected,
                          selectedColor: HeerColors.dustyRose,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : HeerColors.darkMocha,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) => setState(() => selectedFilter = f),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),
                if (filtered.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 50),
                      child: Column(
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 55,
                            color: HeerColors.darkMocha.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No packages purchased yet.',
                            style: TextStyle(
                              color: HeerColors.darkMocha,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...filtered.map(buildPackageCard),
              ],
            ),
          );
        },
      ),
    );
  }
}
