import 'package:flutter/material.dart';

import '../../models/gallery_offer_notification_models.dart';
import '../../services/offer_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';
import '../widgets/customer_nav_shell.dart';

class OfferScreen extends StatelessWidget {
  const OfferScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inShell = CustomerNavScope.maybeOf(context) != null;
    return Scaffold(
      backgroundColor: HeerColors.warmCream,
      appBar: AppBar(
        automaticallyImplyLeading: !inShell,
        title: const Text(
          'Special Offers',
          style: TextStyle(
            color: HeerColors.darkMocha,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: HeerColors.warmCream,
        elevation: 0,
        iconTheme: const IconThemeData(color: HeerColors.darkMocha),
      ),
      body: StreamBuilder<List<OfferItemModel>>(
        stream: OfferRepository.instance.streamOffers(activeOnly: true),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting &&
              !snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: HeerColors.dustyRose),
            );
          }
          final offers = snap.data ?? const [];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Exclusive Beauty Deals',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: HeerColors.darkMocha,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Enjoy special discounts offered by the salon.',
                  style: TextStyle(fontSize: 14, color: HeerColors.darkMocha),
                ),
                const SizedBox(height: 22),
                if (offers.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: HeerColors.softBeige),
                    ),
                    child: const Text(
                      'No active offers available right now.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: HeerColors.darkMocha),
                    ),
                  )
                else
                  ...offers.map((offer) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: HeerColors.softBeige),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(14),
                                ),
                                child: HeerImage(
                                  offer.imageUrl,
                                  height: 190,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 12,
                                right: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: HeerColors.dustyRose,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${offer.discountPercent}% OFF',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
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
                                  offer.title,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: HeerColors.darkMocha,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  offer.description,
                                  style: const TextStyle(
                                    color: HeerColors.darkMocha,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Valid until ${HeerFormatters.longDate(offer.validUntil)}',
                                  style: const TextStyle(
                                    color: HeerColors.elegantGold,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}
