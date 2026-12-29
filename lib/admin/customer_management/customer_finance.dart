import 'package:flutter/material.dart';

import '../../models/customer_model.dart';
import '../../models/package_model.dart';
import '../../models/payment_models.dart';
import '../../services/package_repository.dart';
import '../../services/payment_repository.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';

class CustomerFinanceScreen extends StatelessWidget {
  final CustomerModel customer;

  const CustomerFinanceScreen({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar('Customer Finance'),
      body: StreamBuilder<List<PaymentTransactionModel>>(
        stream: PaymentRepository.instance
            .streamCustomerTransactions(customer.uid),
        builder: (context, txSnap) {
          final txns = txSnap.data ?? const [];
          final paid = txns.fold<int>(0, (s, t) => s + t.collectedAmount);
          final pending =
              txns.fold<int>(0, (s, t) => s + t.outstandingAmount);
          final refunded = txns
              .where((t) => t.status == 'Refunded')
              .fold<int>(0, (s, t) => s + t.amount);

          return StreamBuilder<List<PurchasedPackageModel>>(
            stream: PackageRepository.instance
                .streamCustomerPurchasedPackages(customer.uid),
            builder: (context, pkgSnap) {
              final packages = pkgSnap.data ?? const [];

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    customer.fullName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AdminColors.mocha,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AdminUi.statRow(
                    AdminUi.statCard(
                      icon: Icons.check_circle_outline,
                      label: 'Total paid',
                      value: HeerFormatters.formatPrice(paid),
                      color: AdminColors.green,
                    ),
                    AdminUi.statCard(
                      icon: Icons.hourglass_bottom,
                      label: 'Outstanding',
                      value: HeerFormatters.formatPrice(pending),
                      color: AdminColors.orange,
                    ),
                  ),
                  AdminUi.statRow(
                    AdminUi.statCard(
                      icon: Icons.assignment_return_outlined,
                      label: 'Refunded',
                      value: HeerFormatters.formatPrice(refunded),
                      color: AdminColors.golden,
                    ),
                    AdminUi.statCard(
                      icon: Icons.card_giftcard,
                      label: 'Packages bought',
                      value: '${packages.length}',
                      color: AdminColors.blue,
                    ),
                  ),
                  AdminUi.sectionTitle('Transactions'),
                  if (txns.isEmpty)
                    AdminUi.emptyState(
                      'No transactions recorded for this customer',
                      icon: Icons.receipt_long_outlined,
                    )
                  else
                    ...txns.map(
                      (t) => AdminUi.card(
                        child: Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: AdminColors.softBeige,
                              child: Icon(
                                Icons.receipt_long,
                                color: AdminColors.mocha,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.serviceName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AdminColors.mocha,
                                    ),
                                  ),
                                  Text(
                                    '${HeerFormatters.shortDate(t.date)}  •  ${t.method}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AdminColors.mocha
                                          .withValues(alpha: 0.75),
                                    ),
                                  ),
                                  Text(
                                    t.receiptNumber,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AdminColors.mocha
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  HeerFormatters.formatPrice(t.amount),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AdminColors.mocha,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                AdminUi.statusChip(t.status),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
