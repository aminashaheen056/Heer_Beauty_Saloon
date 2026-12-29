import 'package:flutter/material.dart';

import '../../models/gallery_offer_notification_models.dart';
import '../../models/package_model.dart';
import '../../services/auth_service.dart';
import '../../services/notification_repository.dart';
import '../../services/package_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  String selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.uid;

    return StreamBuilder<List<PurchasedPackageModel>>(
      stream: PackageRepository.instance.streamCustomerPurchasedPackages(uid),
      builder: (context, pkgSnap) {
        final hasPkg = (pkgSnap.data ?? const [])
            .any((p) => p.currentStatus == 'Active');

        return StreamBuilder<List<AppNotificationModel>>(
          stream: NotificationRepository.instance.streamCustomerNotifications(
            uid: uid,
            hasPackage: hasPkg,
          ),
          builder: (context, snap) {
            final notifications = snap.data ?? const [];
            final unreadCount =
                notifications.where((n) => !n.isReadBy(uid)).length;
            final filtered = notifications.where((n) {
              if (selectedFilter == 'All') return true;
              if (selectedFilter == 'Unread') return !n.isReadBy(uid);
              return n.category == selectedFilter;
            }).toList();

            return Scaffold(
              backgroundColor: HeerColors.warmCream,
              appBar: AppBar(
                backgroundColor: HeerColors.warmCream,
                elevation: 0,
                centerTitle: true,
                title: const Text(
                  'Notifications',
                  style: TextStyle(
                    color: HeerColors.darkMocha,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                iconTheme: const IconThemeData(color: HeerColors.darkMocha),
                actions: [
                  TextButton(
                    onPressed: unreadCount == 0
                        ? null
                        : () => NotificationRepository.instance
                            .markAllAsRead(notifications, uid),
                    child: const Text(
                      'Read All',
                      style: TextStyle(
                        color: HeerColors.darkMocha,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: HeerColors.dustyRose,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Stay Updated!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'You have $unreadCount unread notification(s).',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 45,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      children: [
                        'All',
                        'Unread',
                        'Appointment',
                        'Payment',
                        'Offers',
                      ].map((filter) {
                        final isSelected = selectedFilter == filter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 9),
                          child: ChoiceChip(
                            label: Text(filter),
                            selected: isSelected,
                            selectedColor: HeerColors.dustyRose,
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : HeerColors.darkMocha,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                            onSelected: (_) =>
                                setState(() => selectedFilter = filter),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Expanded(
                    child: (snap.connectionState == ConnectionState.waiting &&
                            !snap.hasData)
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: HeerColors.dustyRose,
                            ),
                          )
                        : filtered.isEmpty
                            ? const Center(
                                child: Text(
                                  'No notifications yet.',
                                  style: TextStyle(
                                    color: HeerColors.darkMocha,
                                    fontSize: 15,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                ),
                                itemCount: filtered.length,
                                itemBuilder: (context, index) {
                                  final n = filtered[index];
                                  final isRead = n.isReadBy(uid);
                                  return GestureDetector(
                                    onTap: () => NotificationRepository.instance
                                        .markAsRead(n.id, uid),
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 13),
                                      padding: const EdgeInsets.all(15),
                                      decoration: BoxDecoration(
                                        color: isRead
                                            ? Colors.white
                                            : const Color(0xFFFFEDF1),
                                        borderRadius: BorderRadius.circular(13),
                                        border: Border.all(
                                          color: HeerColors.softBeige,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  n.title,
                                                  style: const TextStyle(
                                                    color: HeerColors.darkMocha,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              if (!isRead)
                                                Container(
                                                  width: 9,
                                                  height: 9,
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: HeerColors.dustyRose,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            n.message,
                                            style: const TextStyle(
                                              color: HeerColors.darkMocha,
                                              fontSize: 13,
                                              height: 1.4,
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            HeerFormatters.timeAgo(n.createdAt),
                                            style: const TextStyle(
                                              color: HeerColors.elegantGold,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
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
              ),
            );
          },
        );
      },
    );
  }
}
