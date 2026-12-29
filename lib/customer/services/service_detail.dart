import 'package:flutter/material.dart';

import '../../theme/heer_theme.dart';
import '../appointment/book_appointment.dart';
import '../data/app_store.dart';

class ServiceDetailScreen extends StatelessWidget {
  final String serviceId;
  final String serviceName;
  final String categoryId;
  final String category;
  final String subcategory;
  final String description;
  final String price;
  final int? priceValue;
  final String duration;
  final int durationMinutes;
  final String image;
  final bool isAvailable;

  const ServiceDetailScreen({
    super.key,
    this.serviceId = '',
    required this.serviceName,
    this.categoryId = '',
    this.category = 'Hair Services',
    this.subcategory = '',
    required this.description,
    required this.price,
    this.priceValue,
    required this.duration,
    this.durationMinutes = 45,
    required this.image,
    this.isAvailable = true,
  });

  static const Color cream = HeerColors.warmCream;
  static const Color mocha = HeerColors.darkMocha;
  static const Color softBeige = HeerColors.softBeige;

  @override
  Widget build(BuildContext context) {
    final numericPrice = priceValue ?? AppStore.parsePrice(price);
    final isConfigured = numericPrice > 0 && durationMinutes > 0;
    final canBook = isAvailable && isConfigured;

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text(
          'Service Details',
          style: TextStyle(color: mocha, fontWeight: FontWeight.bold),
        ),
        backgroundColor: cream,
        foregroundColor: mocha,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeerImage(
              image,
              height: 260,
              width: double.infinity,
              fit: BoxFit.cover,
              fallbackIconSize: 65,
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: softBeige,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          subcategory.isNotEmpty
                              ? '$category › $subcategory'
                              : category,
                          style: const TextStyle(
                            color: mocha,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isAvailable
                              ? HeerColors.success.withValues(alpha: 0.14)
                              : HeerColors.destructive.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isAvailable ? 'Available' : 'Currently Unavailable',
                          style: TextStyle(
                            color: isAvailable
                                ? HeerColors.success
                                : HeerColors.destructive,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    serviceName,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: mocha,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'About This Service',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: mocha,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: mocha,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: softBeige,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Service Price',
                              style: TextStyle(color: mocha, fontSize: 15),
                            ),
                            Text(
                              price,
                              style: const TextStyle(
                                color: mocha,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 25),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Estimated Duration',
                              style: TextStyle(color: mocha, fontSize: 15),
                            ),
                            Text(
                              duration,
                              style: const TextStyle(
                                color: mocha,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 25),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Availability',
                              style: TextStyle(color: mocha, fontSize: 15),
                            ),
                            Text(
                              isAvailable ? 'Available' : 'Unavailable',
                              style: TextStyle(
                                color: isAvailable
                                    ? HeerColors.success
                                    : HeerColors.destructive,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (!isConfigured)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: HeerColors.warning.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: HeerColors.warning.withValues(alpha: 0.4),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: HeerColors.warning,
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'This service price or duration has not been configured by the salon yet. Online booking will be enabled once updated.',
                              style: TextStyle(
                                color: mocha,
                                fontSize: 12.5,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: canBook
                          ? () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BookAppointmentScreen(
                                    serviceId: serviceId,
                                    serviceName: serviceName,
                                    categoryId: categoryId,
                                    serviceCategory: category,
                                    serviceSubcategory: subcategory,
                                    price: numericPrice,
                                    durationMinutes: durationMinutes,
                                    image: image,
                                  ),
                                ),
                              )
                          : null,
                      style: HeerButtons.primary(height: 52, radius: 12),
                      child: Text(
                        !isAvailable
                            ? 'Currently Unavailable'
                            : (!isConfigured
                                ? 'Price Pending — Cannot Book Yet'
                                : 'Book Appointment'),
                      ),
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
}
