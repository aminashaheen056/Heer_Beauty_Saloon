import 'package:flutter/material.dart';

import '../../models/payment_models.dart';
import '../../services/payment_repository.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';

class RevenueReportScreen extends StatefulWidget {
  const RevenueReportScreen({super.key});

  @override
  State<RevenueReportScreen> createState() => _RevenueReportScreenState();
}

class _RevenueReportScreenState extends State<RevenueReportScreen> {
  static const periods = ['7 Days', '30 Days', 'This Month', 'All Time'];

  String _period = '7 Days';

  DateTime _from(DateTime today) {
    switch (_period) {
      case '7 Days':
        return today.subtract(const Duration(days: 6));
      case '30 Days':
        return today.subtract(const Duration(days: 29));
      case 'This Month':
        return DateTime(today.year, today.month, 1);
      default:
        return DateTime(2000);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar('Revenue & Reports'),
      body: StreamBuilder<List<PaymentTransactionModel>>(
        stream: PaymentRepository.instance.streamAllTransactions(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting &&
              !snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AdminColors.blushPink),
            );
          }

          final allTx = snap.data ?? const [];
          final today = HeerFormatters.today();
          final from = _from(today);
          final endToday = DateTime(today.year, today.month, today.day, 23, 59, 59);

          final paidInPeriod = allTx
              .where((t) =>
                  t.collectedAmount > 0 &&
                  !t.date.isBefore(from) &&
                  !t.date.isAfter(endToday))
              .toList();

          final total =
              paidInPeriod.fold<int>(0, (s, t) => s + t.collectedAmount);
          final average =
              paidInPeriod.isEmpty ? 0 : (total / paidInPeriod.length).round();
          final pendingTotal =
              allTx.fold<int>(0, (s, t) => s + t.outstandingAmount);

          final List<MapEntry<String, int>> bars = [];
          if (_period == '7 Days') {
            for (int i = 6; i >= 0; i--) {
              final d = today.subtract(Duration(days: i));
              final amt = paidInPeriod
                  .where((t) => HeerFormatters.sameDay(t.date, d))
                  .fold<int>(0, (s, t) => s + t.collectedAmount);
              bars.add(MapEntry('${d.day}', amt));
            }
          } else {
            final start = _period == 'All Time'
                ? (paidInPeriod.isEmpty
                    ? today
                    : paidInPeriod
                        .map((t) => t.date)
                        .reduce((a, b) => a.isBefore(b) ? a : b))
                : from;
            var cursor = DateTime(start.year, start.month, start.day);
            while (!cursor.isAfter(today)) {
              final end = cursor.add(const Duration(days: 6));
              final weekEnd = end.isAfter(today) ? today : end;
              final weekEndFull = DateTime(
                weekEnd.year,
                weekEnd.month,
                weekEnd.day,
                23,
                59,
                59,
              );
              final amt = paidInPeriod
                  .where((t) =>
                      !t.date.isBefore(cursor) && !t.date.isAfter(weekEndFull))
                  .fold<int>(0, (s, t) => s + t.collectedAmount);
              bars.add(MapEntry(HeerFormatters.dayMonth(cursor), amt));
              cursor = cursor.add(const Duration(days: 7));
            }
            if (bars.length > 8) bars.removeRange(0, bars.length - 8);
          }

          final byCategory = <String, int>{};
          final byMethod = <String, int>{};
          final byService = <String, int>{};
          for (final t in paidInPeriod) {
            final cat =
                t.categoryName.isEmpty ? 'General' : t.categoryName;
            byCategory[cat] = (byCategory[cat] ?? 0) + t.collectedAmount;
            byMethod[t.method] = (byMethod[t.method] ?? 0) + t.collectedAmount;
            byService[t.serviceName] =
                (byService[t.serviceName] ?? 0) + t.collectedAmount;
          }
          final topServices = byService.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AdminUi.filterChips(
                periods,
                _period,
                (v) => setState(() => _period = v),
              ),
              const SizedBox(height: 14),
              AdminUi.statRow(
                AdminUi.statCard(
                  icon: Icons.account_balance_wallet,
                  label: 'Collected Revenue',
                  value: HeerFormatters.formatPrice(total),
                  color: AdminColors.green,
                ),
                AdminUi.statCard(
                  icon: Icons.receipt_long,
                  label: 'Paid transactions',
                  value: '${paidInPeriod.length}',
                  color: AdminColors.blue,
                ),
              ),
              AdminUi.statRow(
                AdminUi.statCard(
                  icon: Icons.trending_up,
                  label: 'Average sale',
                  value: HeerFormatters.formatPrice(average),
                  color: AdminColors.golden,
                ),
                AdminUi.statCard(
                  icon: Icons.hourglass_bottom,
                  label: 'Still pending',
                  value: HeerFormatters.formatPrice(pendingTotal),
                  color: AdminColors.orange,
                ),
              ),
              AdminUi.sectionTitle(
                _period == '7 Days' ? 'Daily Revenue' : 'Weekly Revenue',
              ),
              AdminUi.card(
                child: bars.isEmpty
                    ? const Text(
                        'No data for this period',
                        style: TextStyle(color: AdminColors.mocha),
                      )
                    : AdminBarChart(data: bars),
              ),
              AdminUi.sectionTitle('By Category'),
              AdminUi.card(child: AdminHBars(data: byCategory)),
              AdminUi.sectionTitle('By Payment Method'),
              AdminUi.card(
                child: AdminHBars(data: byMethod, color: AdminColors.blushPink),
              ),
              AdminUi.sectionTitle('Top Services & Packages'),
              if (topServices.isEmpty)
                AdminUi.card(
                  child: const Text(
                    'No paid transactions recorded in this period',
                    style: TextStyle(color: AdminColors.mocha),
                  ),
                )
              else
                AdminUi.card(
                  child: Column(
                    children: [
                      for (int i = 0; i < topServices.length && i < 5; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 13,
                                backgroundColor:
                                    AdminColors.golden.withValues(alpha: 0.2),
                                child: Text(
                                  '${i + 1}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AdminColors.mocha,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  topServices[i].key,
                                  style: const TextStyle(
                                    color: AdminColors.mocha,
                                  ),
                                ),
                              ),
                              Text(
                                HeerFormatters.formatPrice(
                                  topServices[i].value,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AdminColors.mocha,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}
