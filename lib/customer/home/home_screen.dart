import 'package:flutter/material.dart';

import '../../models/customer_model.dart';
import '../../models/gallery_offer_notification_models.dart';
import '../../models/package_model.dart';
import '../../models/salon_settings_model.dart';
import '../../models/service_models.dart';
import '../../models/staff_model.dart';
import '../../services/auth_service.dart';
import '../../services/category_repository.dart';
import '../../services/customer_repository.dart';
import '../../services/gallery_repository.dart';
import '../../services/offer_repository.dart';
import '../../services/package_repository.dart';
import '../../services/salon_settings_repository.dart';
import '../../services/service_repository.dart';
import '../../services/staff_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';
import '../appointment/book_appointment.dart';
import '../appointment/my_appointment_screen.dart';
import '../authentication/logout_helper.dart';
import '../finance/transaction_history.dart';
import '../gallery&offer/gallery_screen.dart';
import '../gallery&offer/offer_screen.dart';
import '../profile_setting/about_screen.dart';
import '../profile_setting/contact_us.dart';
import '../profile_setting/help_support_screen.dart';
import '../profile_setting/my_profile.dart';
import '../profile_setting/privacy_policy_screen.dart';
import '../profile_setting/setting.dart';
import '../services/beautician_detail.dart';
import '../services/category_services_screen.dart';
import '../services/service_detail.dart';
import '../services_packages/all_packages.dart';
import '../services_packages/purchased_packages.dart';
import '../widgets/customer_nav_shell.dart';
import 'favourite_services.dart';
import 'notification_screen.dart';
import 'search_screen.dart';

class SalonColors {
  static const Color cream = HeerColors.warmCream;
  static const Color blushPink = HeerColors.dustyRose;
  static const Color white = HeerColors.white;
  static const Color mocha = HeerColors.darkMocha;
  static const Color golden = HeerColors.elegantGold;
  static const Color softBeige = HeerColors.softBeige;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Widget sectionHeader(String title, VoidCallback? onSeeAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: SalonColors.mocha,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (onSeeAll != null)
          GestureDetector(
            onTap: onSeeAll,
            child: const Text(
              'See all',
              style: TextStyle(
                color: SalonColors.golden,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }

  Widget imageTile(String image, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              HeerImage(image, fit: BoxFit.cover),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  color: SalonColors.mocha.withValues(alpha: 0.78),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: SalonColors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openTabOrPush(int tabIndex, Widget fallbackScreen) {
    final nav = CustomerNavScope.maybeOf(context);
    if (nav != null) {
      nav.goToTab(tabIndex);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => fallbackScreen),
    );
  }

  Widget drawerItem({
    required BuildContext drawerContext,
    required String title,
    required Widget screen,
    int? tabIndex,
  }) {
    return ListTile(
      dense: true,
      title: Text(
        title,
        style: const TextStyle(
          color: SalonColors.mocha,
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: () {
        Navigator.pop(drawerContext);
        if (tabIndex != null) {
          _openTabOrPush(tabIndex, screen);
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => screen),
          );
        }
      },
    );
  }

  Widget drawerSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 12, bottom: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: SalonColors.golden,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget categoryCard({
    required ServiceCategoryModel category,
    required int serviceCount,
  }) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CategoryServicesScreen(
            categoryId: category.id,
            categoryName: category.name,
            subtitle: category.description,
          ),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: SalonColors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: SalonColors.mocha.withValues(alpha: 0.10),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(15),
                ),
                child: HeerImage(
                  category.imageUrl,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  fallbackIcon: Icons.spa_outlined,
                  fallbackIconSize: 45,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: SalonColors.mocha,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$serviceCount services',
                    style: const TextStyle(
                      color: SalonColors.golden,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.uid;

    return StreamBuilder<CustomerModel?>(
      stream: CustomerRepository.instance.streamCustomer(uid),
      builder: (context, customerSnap) {
        final customerName = customerSnap.data?.fullName ??
            AuthService.instance.displayName;
        final customerEmail = customerSnap.data?.email ??
            AuthService.instance.email;

        return StreamBuilder<SalonSettings>(
          stream: SalonSettingsRepository.instance.streamSettings(),
          builder: (context, settingsSnap) {
            final settings = settingsSnap.data ?? const SalonSettings();

            return Scaffold(
              backgroundColor: SalonColors.cream,
              drawer: Builder(
                builder: (drawerContext) {
                  return Drawer(
                    backgroundColor: SalonColors.cream,
                    child: SafeArea(
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: 25,
                              horizontal: 20,
                            ),
                            decoration: const BoxDecoration(
                              color: SalonColors.blushPink,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const CircleAvatar(
                                  radius: 38,
                                  backgroundColor: SalonColors.white,
                                  backgroundImage:
                                      AssetImage('assets/images/logo.png'),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  customerName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: SalonColors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  customerEmail,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: SalonColors.white,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: ListView(
                              padding: EdgeInsets.zero,
                              children: [
                                drawerSectionTitle('ACCOUNT'),
                                drawerItem(
                                  drawerContext: drawerContext,
                                  title: 'My Profile',
                                  screen: const MyProfileScreen(),
                                  tabIndex: CustomerTab.profile,
                                ),
                                drawerItem(
                                  drawerContext: drawerContext,
                                  title: 'Settings',
                                  screen: const SettingScreen(),
                                ),
                                const Divider(color: SalonColors.softBeige),
                                drawerSectionTitle('PAYMENTS & PACKAGES'),
                                drawerItem(
                                  drawerContext: drawerContext,
                                  title: 'Payment History',
                                  screen: const TransactionHistoryScreen(),
                                ),
                                drawerItem(
                                  drawerContext: drawerContext,
                                  title: 'Beauty Packages',
                                  screen: const AllPackagesScreen(),
                                ),
                                drawerItem(
                                  drawerContext: drawerContext,
                                  title: 'My Purchased Packages',
                                  screen: const PurchasedPackagesScreen(),
                                ),
                                const Divider(color: SalonColors.softBeige),
                                drawerSectionTitle('MORE'),
                                drawerItem(
                                  drawerContext: drawerContext,
                                  title: 'Contact Us',
                                  screen: const ContactUsScreen(),
                                ),
                                drawerItem(
                                  drawerContext: drawerContext,
                                  title: 'Help & Support',
                                  screen: const HelpSupportScreen(),
                                ),
                                drawerItem(
                                  drawerContext: drawerContext,
                                  title: 'Privacy Policy',
                                  screen: const PrivacyPolicyScreen(),
                                ),
                                drawerItem(
                                  drawerContext: drawerContext,
                                  title: 'About Us',
                                  screen: const AboutScreen(),
                                ),
                              ],
                            ),
                          ),
                          const Divider(color: SalonColors.softBeige),
                          ListTile(
                            leading: const Icon(
                              Icons.logout,
                              color: SalonColors.mocha,
                            ),
                            title: const Text(
                              'Logout',
                              style: TextStyle(
                                color: SalonColors.mocha,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(drawerContext);
                              confirmLogout(context);
                            },
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  );
                },
              ),
              appBar: AppBar(
                automaticallyImplyLeading: false,
                backgroundColor: SalonColors.cream,
                elevation: 0,
                leading: Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(Icons.menu, color: SalonColors.mocha),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                ),
                title: Text(
                  settings.salonName,
                  style: const TextStyle(
                    color: SalonColors.mocha,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                centerTitle: true,
                actions: [
                  IconButton(
                    icon: const Icon(
                      Icons.favorite_border,
                      color: SalonColors.mocha,
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FavouriteServicesScreen(),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.notifications_none,
                      color: SalonColors.mocha,
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationScreen(),
                      ),
                    ),
                  ),
                ],
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, $customerName!',
                      style: const TextStyle(
                        color: SalonColors.mocha,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      settings.tagline,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Search Bar
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SearchServiceScreen(),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: SalonColors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: SalonColors.softBeige),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.search, color: SalonColors.mocha),
                            SizedBox(width: 10),
                            Text(
                              'Search for services...',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Live Special Offers Banner from Firestore
                    StreamBuilder<List<OfferItemModel>>(
                      stream: OfferRepository.instance.streamOffers(
                        activeOnly: true,
                      ),
                      builder: (context, offerSnap) {
                        final offers = offerSnap.data ?? const [];
                        final featured = offers.firstOrNull;
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: SalonColors.blushPink,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'SPECIAL OFFERS',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      featured != null
                                          ? 'Get ${featured.discountPercent}% OFF'
                                          : 'Salon Deals & Offers',
                                      style: const TextStyle(
                                        color: SalonColors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      featured != null
                                          ? featured.title
                                          : 'Check current promotions from our salon',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: SalonColors.mocha,
                                        foregroundColor: SalonColors.white,
                                      ),
                                      onPressed: () => _openTabOrPush(
                                        CustomerTab.offers,
                                        const OfferScreen(),
                                      ),
                                      child: const Text('View Offers'),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: HeerImage(
                                  featured?.imageUrl ??
                                      'assets/images/salon_lounge.jpg',
                                  width: 100,
                                  height: 135,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 25),

                    // Live Main Categories from Firestore
                    StreamBuilder<List<ServiceCategoryModel>>(
                      stream: CategoryRepository.instance.streamCategories(
                        activeOnly: true,
                      ),
                      builder: (context, catSnap) {
                        final cats = catSnap.data ?? const [];
                        return StreamBuilder<List<ServiceItemModel>>(
                          stream: ServiceRepository.instance.streamServices(
                            activeOnly: true,
                          ),
                          builder: (context, svcSnap) {
                            final svcs = svcSnap.data ?? const [];
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Explore Categories',
                                      style: TextStyle(
                                        color: SalonColors.mocha,
                                        fontSize: 19,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '${cats.length} Categories',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                if (cats.isEmpty)
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: SalonColors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: SalonColors.softBeige,
                                      ),
                                    ),
                                    child: const Text(
                                      'No services added yet. Please check back once the salon configures its menu.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: SalonColors.mocha,
                                      ),
                                    ),
                                  )
                                else
                                  GridView.builder(
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 14,
                                      mainAxisSpacing: 14,
                                      childAspectRatio: 0.90,
                                    ),
                                    itemCount: cats.length,
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemBuilder: (context, index) {
                                      final cat = cats[index];
                                      final count = svcs
                                          .where((s) => s.categoryId == cat.id)
                                          .length;
                                      return categoryCard(
                                        category: cat,
                                        serviceCount: count,
                                      );
                                      },
                                    ),
                                  if (svcs.isNotEmpty) ...[
                                    const SizedBox(height: 25),
                                    sectionHeader(
                                      'Featured Services',
                                      () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const SearchServiceScreen(),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      height: 195,
                                      child: ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        itemCount:
                                            svcs.length > 10 ? 10 : svcs.length,
                                        itemBuilder: (context, i) {
                                          final s = svcs[i];
                                          final priceLabel = s.price > 0
                                              ? HeerFormatters.formatPrice(
                                                  s.price,
                                                )
                                              : 'Price pending';
                                          final durLabel = s.durationMinutes > 0
                                              ? HeerFormatters.durationText(
                                                  s.durationMinutes,
                                                )
                                              : 'Duration pending';
                                          return GestureDetector(
                                            onTap: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    ServiceDetailScreen(
                                                  serviceId: s.id,
                                                  serviceName: s.name,
                                                  categoryId: s.categoryId,
                                                  category: s.categoryName,
                                                  subcategory:
                                                      s.subcategoryName,
                                                  description: s.description,
                                                  price: priceLabel,
                                                  priceValue: s.price,
                                                  duration: durLabel,
                                                  durationMinutes:
                                                      s.durationMinutes,
                                                  image: s.imageUrl,
                                                  isAvailable: s.available,
                                                ),
                                              ),
                                            ),
                                            child: Container(
                                              width: 155,
                                              margin: const EdgeInsets.only(
                                                right: 12,
                                              ),
                                              decoration: BoxDecoration(
                                                color: SalonColors.white,
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                border: Border.all(
                                                  color: SalonColors.softBeige,
                                                ),
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  ClipRRect(
                                                    borderRadius:
                                                        const BorderRadius
                                                            .vertical(
                                                      top: Radius.circular(13),
                                                    ),
                                                    child: HeerImage(
                                                      s.imageUrl,
                                                      width: double.infinity,
                                                      height: 105,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                      9,
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          s.name,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              const TextStyle(
                                                            color: SalonColors
                                                                .mocha,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 13,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          height: 2,
                                                        ),
                                                        Text(
                                                          s.subcategoryName,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              const TextStyle(
                                                            color: SalonColors
                                                                .golden,
                                                            fontSize: 11,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          height: 4,
                                                        ),
                                                        Text(
                                                          priceLabel,
                                                          style: TextStyle(
                                                            color: s.price > 0
                                                                ? SalonColors
                                                                    .mocha
                                                                : HeerColors
                                                                    .warning,
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w700,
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
                                    ),
                                  ],
                              ],
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 25),

                    // Live Beauty Packages from Firestore
                    sectionHeader(
                      'Beauty Packages',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AllPackagesScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    StreamBuilder<List<PackageModel>>(
                      stream: PackageRepository.instance.streamPackages(
                        activeOnly: true,
                      ),
                      builder: (context, pkgSnap) {
                        final pkgs = pkgSnap.data ?? const [];
                        if (pkgs.isEmpty) {
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: SalonColors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: SalonColors.softBeige),
                            ),
                            child: const Text(
                              'No beauty packages available yet.',
                              style: TextStyle(color: SalonColors.mocha),
                            ),
                          );
                        }
                        return SizedBox(
                          height: 170,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: pkgs.length,
                            itemBuilder: (context, i) {
                              final p = pkgs[i];
                              return imageTile(
                                p.imageUrl,
                                p.name,
                                () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const AllPackagesScreen(),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 25),

                    // Live Registered Beauticians from Firestore
                    sectionHeader('Meet Our Beauticians', null),
                    const SizedBox(height: 12),
                    StreamBuilder<List<StaffMemberModel>>(
                      stream: StaffRepository.instance.streamStaff(
                        activeOnly: true,
                      ),
                      builder: (context, staffSnap) {
                        final beauticians = (staffSnap.data ?? const [])
                            .where((s) => s.active)
                            .toList();
                        if (beauticians.isEmpty) {
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: SalonColors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: SalonColors.softBeige),
                            ),
                            child: const Text(
                              'No staff members added yet.',
                              style: TextStyle(color: SalonColors.mocha),
                            ),
                          );
                        }
                        return SizedBox(
                          height: 122,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: beauticians.length,
                            itemBuilder: (context, i) {
                              final b = beauticians[i];
                              return GestureDetector(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        BeauticianDetailScreen(staff: b),
                                  ),
                                ),
                                child: Container(
                                  width: 90,
                                  margin: const EdgeInsets.only(right: 14),
                                  child: Column(
                                    children: [
                                      CircleAvatar(
                                        radius: 38,
                                        backgroundColor: SalonColors.softBeige,
                                        backgroundImage: b.imageUrl.isEmpty
                                            ? null
                                            : heerImageProvider(b.imageUrl),
                                        child: b.imageUrl.isEmpty
                                            ? const Icon(
                                                Icons.person,
                                                color: SalonColors.mocha,
                                                size: 34,
                                              )
                                            : null,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        b.name.split(' ').first,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: SalonColors.mocha,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 25),

                    // Book Appointment Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: SalonColors.mocha,
                          foregroundColor: SalonColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BookAppointmentScreen(),
                          ),
                        ),
                        child: const Text(
                          'Book an Appointment',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),

                    // Live Gallery Preview from Firestore
                    const Text(
                      'Our Beauty Gallery',
                      style: TextStyle(
                        color: SalonColors.mocha,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Explore curated salon photography and inspiration.',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    StreamBuilder<List<GalleryItemModel>>(
                      stream: GalleryRepository.instance.streamGallery(
                        visibleOnly: true,
                      ),
                      builder: (context, galSnap) {
                        final gallery = galSnap.data ?? const [];
                        if (gallery.isEmpty) {
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: SalonColors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: SalonColors.softBeige),
                            ),
                            child: const Text(
                              'Beauty Gallery is being curated by the salon.',
                              style: TextStyle(color: SalonColors.mocha),
                            ),
                          );
                        }
                        return SizedBox(
                          height: 150,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: gallery.length.clamp(0, 8),
                            itemBuilder: (context, i) {
                              final item = gallery[i];
                              return GestureDetector(
                                onTap: () => _openTabOrPush(
                                  CustomerTab.gallery,
                                  const GalleryScreen(),
                                ),
                                child: Container(
                                  width: 115,
                                  margin: const EdgeInsets.only(right: 10),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: HeerImage(
                                      item.imageUrl,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: SalonColors.mocha,
                          side: const BorderSide(color: SalonColors.blushPink),
                        ),
                        onPressed: () => _openTabOrPush(
                          CustomerTab.gallery,
                          const GalleryScreen(),
                        ),
                        child: const Text('View Our Gallery'),
                      ),
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
              bottomNavigationBar: CustomerNavScope.maybeOf(context) != null
                  ? null
                  : CustomerBottomNavBar(
                      currentIndex: CustomerTab.home,
                      onTap: (index) {
                        if (index == CustomerTab.appointments) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MyAppointmentScreen(),
                            ),
                          );
                        } else if (index == CustomerTab.gallery) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const GalleryScreen(),
                            ),
                          );
                        } else if (index == CustomerTab.offers) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const OfferScreen(),
                            ),
                          );
                        } else if (index == CustomerTab.profile) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MyProfileScreen(),
                            ),
                          );
                        }
                      },
                    ),
            );
          },
        );
      },
    );
  }
}
