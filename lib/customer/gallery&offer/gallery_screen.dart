import 'package:flutter/material.dart';

import '../../models/gallery_offer_notification_models.dart';
import '../../services/gallery_repository.dart';
import '../../theme/heer_theme.dart';
import '../widgets/customer_nav_shell.dart';
import 'offer_screen.dart';

class GalleryColors {
  static const Color cream = HeerColors.warmCream;
  static const Color blushPink = HeerColors.dustyRose;
  static const Color white = HeerColors.white;
  static const Color mocha = HeerColors.darkMocha;
  static const Color golden = HeerColors.elegantGold;
  static const Color softBeige = HeerColors.softBeige;
}

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  String selectedCategory = 'All';

  List<String> get categories => ['All', ...GalleryItemModel.defaultCategories];

  void showImagePreview(BuildContext context, GalleryItemModel item) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: GalleryColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: HeerImage(
                    item.imageUrl,
                    width: double.infinity,
                    height: 300,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: GalleryColors.mocha,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  item.category,
                  style: const TextStyle(
                    color: GalleryColors.golden,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GalleryColors.blushPink,
                    foregroundColor: GalleryColors.white,
                  ),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void openOffers() {
    final nav = CustomerNavScope.maybeOf(context);
    if (nav != null) {
      nav.goToTab(CustomerTab.offers);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const OfferScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inShell = CustomerNavScope.maybeOf(context) != null;
    return Scaffold(
      backgroundColor: GalleryColors.cream,
      appBar: AppBar(
        automaticallyImplyLeading: !inShell,
        backgroundColor: GalleryColors.cream,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Beauty Gallery',
          style: TextStyle(
            color: GalleryColors.mocha,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      body: StreamBuilder<List<GalleryItemModel>>(
        stream: GalleryRepository.instance.streamGallery(visibleOnly: true),
        builder: (context, snap) {
          final allImages = snap.data ?? const [];
          final filteredImages = selectedCategory == 'All'
              ? allImages
              : allImages
                  .where((img) => img.category == selectedCategory)
                  .toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.asset(
                    'assets/images/salon_banner.png',
                    height: 170,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Salon Style Inspiration',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: GalleryColors.mocha,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Curated studio looks across haircuts, hair styling, bridal & party makeup, skincare, manicure, pedicure, and mehndi designs.',
                  style: TextStyle(
                    fontSize: 13,
                    color: GalleryColors.mocha,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Special Offers',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: GalleryColors.mocha,
                      ),
                    ),
                    TextButton(
                      onPressed: openOffers,
                      child: const Text(
                        'View All',
                        style: TextStyle(
                          color: GalleryColors.mocha,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: openOffers,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Stack(
                      children: [
                        Image.asset(
                          'assets/images/makeup_bridal.jpg',
                          height: 140,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                        Container(
                          height: 140,
                          width: double.infinity,
                          color: Colors.black.withValues(alpha: 0.42),
                          padding: const EdgeInsets.all(18),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Special Beauty Deals',
                                style: TextStyle(
                                  color: GalleryColors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Explore active promotions configured by our salon.',
                                style: TextStyle(
                                  color: GalleryColors.white,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Explore Offers →',
                                style: TextStyle(
                                  color: GalleryColors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Curated Gallery',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: GalleryColors.mocha,
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  height: 42,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected = selectedCategory == category;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: isSelected,
                          selectedColor: GalleryColors.blushPink,
                          backgroundColor: GalleryColors.white,
                          labelStyle: TextStyle(
                            color:
                                isSelected ? Colors.white : GalleryColors.mocha,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          onSelected: (_) =>
                              setState(() => selectedCategory = category),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                if (snap.connectionState == ConnectionState.waiting &&
                    !snap.hasData)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(
                        color: GalleryColors.blushPink,
                      ),
                    ),
                  )
                else if (filteredImages.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: GalleryColors.softBeige),
                    ),
                    child: const Text(
                      'No gallery images available in this category yet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: GalleryColors.mocha),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredImages.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.78,
                    ),
                    itemBuilder: (context, index) {
                      final image = filteredImages[index];
                      return GestureDetector(
                        onTap: () => showImagePreview(context, image),
                        child: Container(
                          decoration: BoxDecoration(
                            color: GalleryColors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: GalleryColors.softBeige),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(11),
                                  ),
                                  child: HeerImage(
                                    image.imageUrl,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      image.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: GalleryColors.mocha,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      image.category,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: GalleryColors.golden,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}
