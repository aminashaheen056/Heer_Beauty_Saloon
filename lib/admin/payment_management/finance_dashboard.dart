import 'package:flutter/material.dart';

import '../../models/payment_models.dart';
import '../../services/payment_repository.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';
import '../notification/revenue_report_screen.dart';
import 'all_transactions.dart';
import 'manage_payments.dart';
import 'refund_payement_management.dart';

class FinanceDashboardScreen extends StatefulWidget {
  const FinanceDashboardScreen({super.key});

  @override
  State<FinanceDashboardScreen> createState() => _FinanceDashboardScreenState();
}

class _FinanceDashboardScreenState extends State<FinanceDashboardScreen> {
  void _go(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar('Finance Dashboard'),
      body: StreamBuilder<List<PaymentTransactionModel>>(
        stream: PaymentRepository.instance.streamAllTransactions(),
        builder: (context, txSnap) {
          final txns = txSnap.data ?? const [];
          return StreamBuilder<List<RefundRequestModel>>(
            stream: PaymentRepository.instance.streamRefunds(),
            builder: (context, refSnap) {
              final refunds = refSnap.data ?? const [];
              final today = HeerFormatters.today();
              final monthStart = DateTime(today.year, today.month, 1);

              final collectedList =
                  txns.where((t) => t.collectedAmount > 0).toList();
              final totalCollected =
                  collectedList.fold<int>(0, (s, t) => s + t.collectedAmount);
              final todayRevenue = collectedList
                  .where((t) => HeerFormatters.sameDay(t.date, today))
                  .fold<int>(0, (s, t) => s + t.collectedAmount);
              final monthRevenue = collectedList
                  .where((t) => !t.date.isBefore(monthStart))
                  .fold<int>(0, (s, t) => s + t.collectedAmount);
              final pendingAmount =
                  txns.fold<int>(0, (s, t) => s + t.outstandingAmount);
              final refundedAmount = txns
                  .where((t) => t.status == 'Refunded')
                  .fold<int>(0, (s, t) => s + t.amount);
              final pendingRefunds =
                  refunds.where((r) => r.status == 'Pending').length;

              final weekly = <MapEntry<String, int>>[];
              for (int i = 6; i >= 0; i--) {
                final d = today.subtract(Duration(days: i));
                final amt = collectedList
                    .where((t) => HeerFormatters.sameDay(t.date, d))
                    .fold<int>(0, (s, t) => s + t.collectedAmount);
                weekly.add(MapEntry('${d.day}', amt));
              }

              final byMethod = <String, int>{};
              for (final t in collectedList) {
                byMethod[t.method] =
                    (byMethod[t.method] ?? 0) + t.collectedAmount;
              }

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AdminColors.mocha, Color(0xFF8B6A4F)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total collected revenue',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          HeerFormatters.formatPrice(totalCollected),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Today ${HeerFormatters.formatPrice(todayRevenue)}  •  This month ${HeerFormatters.formatPrice(monthRevenue)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AdminUi.statRow(
                    AdminUi.statCard(
                      icon: Icons.hourglass_bottom,
                      label: 'Pending payments',
                      value: HeerFormatters.formatPrice(pendingAmount),
                      color: AdminColors.orange,
                      onTap: () => _go(const ManagePaymentsScreen()),
                    ),
                    AdminUi.statCard(
                      icon: Icons.assignment_return_outlined,
                      label: 'Refunded',
                      value: HeerFormatters.formatPrice(refundedAmount),
                      color: AdminColors.golden,
                      onTap: () => _go(const RefundManagementScreen()),
                    ),
                  ),
                  AdminUi.statRow(
                    AdminUi.statCard(
                      icon: Icons.receipt_long,
                      label: 'Transactions',
                      value: '${txns.length}',
                      color: AdminColors.blue,
                      onTap: () => _go(const AllTransactionsScreen()),
                    ),
                    AdminUi.statCard(
                      icon: Icons.pending_actions,
                      label: 'Refund requests',
                      value: '$pendingRefunds',
                      color: AdminColors.red,
                      onTap: () => _go(const RefundManagementScreen()),
                    ),
                  ),
                  AdminUi.sectionTitle('Last 7 Days'),
                  AdminUi.card(child: AdminBarChart(data: weekly)),
                  AdminUi.sectionTitle('Collected by Payment Method'),
                  AdminUi.card(child: AdminHBars(data: byMethod)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: AdminUi.primaryButton(
                          'TRANSACTIONS',
                          () => _go(const AllTransactionsScreen()),
                          icon: Icons.receipt_long,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AdminUi.primaryButton(
                          'FULL REPORT',
                          () => _go(const RevenueReportScreen()),
                          icon: Icons.bar_chart,
                          color: AdminColors.mocha,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
