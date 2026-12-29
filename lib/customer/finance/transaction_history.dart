import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../models/payment_models.dart';
import '../../services/auth_service.dart';
import '../../services/payment_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  String selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.uid;

    return Scaffold(
      backgroundColor: HeerColors.warmCream,
      appBar: AppBar(
        title: const Text(
          'Payment History',
          style: TextStyle(
            color: HeerColors.darkMocha,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: HeerColors.warmCream,
        elevation: 0,
        iconTheme: const IconThemeData(color: HeerColors.darkMocha),
      ),
      body: StreamBuilder<List<PaymentTransactionModel>>(
        stream: PaymentRepository.instance.streamCustomerTransactions(uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting &&
              !snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: HeerColors.dustyRose),
            );
          }

          final transactions = snap.data ?? const [];
          final filtered = selectedFilter == 'All'
              ? transactions
              : transactions.where((t) => t.status == selectedFilter).toList();
          final totalPaid =
              transactions.fold<int>(0, (s, t) => s + t.collectedAmount);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: HeerColors.darkMocha,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Amount Paid',
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        HeerFormatters.formatPrice(totalPaid),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Transactions',
                            style: TextStyle(color: Colors.white),
                          ),
                          Text(
                            '${transactions.length}',
                            style: const TextStyle(
                              color: HeerColors.elegantGold,
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Your Transactions',
                  style: TextStyle(
                    color: HeerColors.darkMocha,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                Wrap(
                  spacing: 8,
                  children: [
                    'All',
                    PaymentStatus.paid,
                    PaymentStatus.partiallyPaid,
                    PaymentStatus.pending,
                    PaymentStatus.refunded,
                    PaymentStatus.failed,
                  ].map((filter) {
                    final isSelected = selectedFilter == filter;
                    return ChoiceChip(
                      label: Text(filter),
                      selected: isSelected,
                      selectedColor: HeerColors.dustyRose,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color:
                            isSelected ? Colors.white : HeerColors.darkMocha,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) =>
                          setState(() => selectedFilter = filter),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                if (filtered.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: Text(
                        'No transactions recorded.',
                        style: TextStyle(color: HeerColors.darkMocha),
                      ),
                    ),
                  )
                else
                  ...filtered.map((t) {
                    Color statusColor;
                    if (t.status == PaymentStatus.paid) {
                      statusColor = HeerColors.success;
                    } else if (t.status == PaymentStatus.pending ||
                        t.status == PaymentStatus.partiallyPaid) {
                      statusColor = HeerColors.warning;
                    } else if (t.status == PaymentStatus.refunded) {
                      statusColor = HeerColors.elegantGold;
                    } else {
                      statusColor = HeerColors.destructive;
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 15),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: HeerColors.softBeige),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  t.serviceName,
                                  style: const TextStyle(
                                    color: HeerColors.darkMocha,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text(
                                HeerFormatters.formatPrice(t.amount),
                                style: const TextStyle(
                                  color: HeerColors.darkMocha,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Receipt ID: ${t.receiptNumber}',
                            style: const TextStyle(
                              color: HeerColors.darkMocha,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Date: ${HeerFormatters.shortDate(t.date)}',
                            style: const TextStyle(
                              color: HeerColors.darkMocha,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Payment Method: ${t.method}',
                            style: const TextStyle(
                              color: HeerColors.darkMocha,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Payment Status',
                                style: TextStyle(
                                  color: HeerColors.darkMocha,
                                  fontSize: 13,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  t.status,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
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
