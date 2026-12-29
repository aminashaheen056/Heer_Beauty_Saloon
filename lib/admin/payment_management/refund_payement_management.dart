import 'package:flutter/material.dart';

import '../../models/payment_models.dart';
import '../../services/auth_service.dart';
import '../../services/payment_repository.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';

class RefundManagementScreen extends StatefulWidget {
  const RefundManagementScreen({super.key});

  @override
  State<RefundManagementScreen> createState() => _RefundManagementScreenState();
}

class _RefundManagementScreenState extends State<RefundManagementScreen> {
  Future<void> _approve(RefundRequestModel r) async {
    final ok = await AdminUi.confirm(
      context,
      title: 'Approve refund?',
      message:
          'Refund ${HeerFormatters.formatPrice(r.amount)} to ${r.customerName}. The transaction will be marked as Refunded.',
      confirmText: 'Approve',
    );
    if (!ok) return;
    final res = await PaymentRepository.instance.processRefund(
      refund: r,
      approve: true,
      processedBy: AuthService.instance.displayName,
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? 'Refund approved'
          : (res.errorMessage ?? 'Could not approve refund'),
      isError: !res.success,
    );
  }

  Future<void> _reject(RefundRequestModel r) async {
    final ok = await AdminUi.confirm(
      context,
      title: 'Reject refund?',
      message: 'The customer will be notified that this refund was rejected.',
      confirmText: 'Reject',
      danger: true,
    );
    if (!ok) return;
    final res = await PaymentRepository.instance.processRefund(
      refund: r,
      approve: false,
      processedBy: AuthService.instance.displayName,
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? 'Refund rejected'
          : (res.errorMessage ?? 'Could not reject refund'),
      isError: !res.success,
    );
  }

  Future<void> _newRefund(
    List<PaymentTransactionModel> allTx,
    List<RefundRequestModel> allRefunds,
  ) async {
    final pendingTxIds = allRefunds
        .where((r) => r.status == 'Pending')
        .map((r) => r.transactionId)
        .toSet();
    final eligible = allTx
        .where(
          (t) =>
              t.collectedAmount > 0 &&
              t.status != 'Refunded' &&
              !pendingTxIds.contains(t.id),
        )
        .toList();

    if (eligible.isEmpty) {
      AdminUi.snack(context, 'No paid transactions available for refund');
      return;
    }

    final formKey = GlobalKey<FormState>();
    final amount =
        TextEditingController(text: '${eligible.first.collectedAmount}');
    final reason = TextEditingController();
    PaymentTransactionModel tx = eligible.first;

    final ok = await AdminUi.formDialog(
      context,
      title: 'New Refund Request',
      formKey: formKey,
      confirmText: 'Create',
      fields: (setState) => Column(
        children: [
          AdminUi.dropdown<PaymentTransactionModel>(
            value: tx,
            items: eligible,
            label: 'Transaction',
            icon: Icons.receipt_long_outlined,
            itemLabel: (t) =>
                '${t.customerName} - ${t.serviceName} (${HeerFormatters.formatPrice(t.collectedAmount)})',
            onChanged: (v) => setState(() {
              tx = v ?? tx;
              amount.text = '${tx.collectedAmount}';
            }),
          ),
          AdminUi.field(
            amount,
            'Refund amount (Rs.)',
            icon: Icons.payments_outlined,
            keyboardType: TextInputType.number,
            validator: (v) {
              final n = int.tryParse((v ?? '').trim());
              if (n == null || n <= 0) return 'Enter a valid amount';
              if (n > tx.collectedAmount) {
                return 'Cannot exceed ${HeerFormatters.formatPrice(tx.collectedAmount)}';
              }
              return null;
            },
          ),
          AdminUi.field(
            reason,
            'Reason',
            icon: Icons.notes,
            maxLines: 3,
            validator: AdminUi.validateRequired,
          ),
        ],
      ),
    );

    if (!ok) return;
    final res = await PaymentRepository.instance.createRefundRequest(
      transaction: tx,
      amount: int.parse(amount.text.trim()),
      reason: reason.text.trim(),
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? 'Refund request created'
          : (res.errorMessage ?? 'Could not create refund request'),
      isError: !res.success,
    );
  }

  Widget _card(RefundRequestModel r) {
    return AdminUi.card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.customerName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AdminColors.mocha,
                      ),
                    ),
                    Text(
                      '${r.serviceName}  •  ${r.receiptNumber}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AdminColors.mocha.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    HeerFormatters.formatPrice(r.amount),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AdminColors.mocha,
                    ),
                  ),
                  const SizedBox(height: 4),
                  AdminUi.statusChip(r.status),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            r.reason,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AdminColors.mocha,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Requested ${HeerFormatters.longDate(r.date)}  •  Paid via ${r.paymentMethod}',
            style: TextStyle(
              fontSize: 11.5,
              color: AdminColors.mocha.withValues(alpha: 0.6),
            ),
          ),
          if (r.status == 'Pending') ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                AdminUi.smallButton(
                  'Approve',
                  () => _approve(r),
                  color: AdminColors.green,
                ),
                AdminUi.smallButton(
                  'Reject',
                  () => _reject(r),
                  color: AdminColors.red,
                  outlined: true,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _tab(List<RefundRequestModel> all, String status) {
    final items = all.where((r) => r.status == status).toList();
    if (items.isEmpty) {
      return AdminUi.emptyState(
        'No ${status.toLowerCase()} refunds',
        icon: Icons.assignment_return_outlined,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      itemCount: items.length,
      itemBuilder: (context, i) => _card(items[i]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<RefundRequestModel>>(
      stream: PaymentRepository.instance.streamRefunds(),
      builder: (context, refSnap) {
        final refunds = refSnap.data ?? const [];
        int count(String s) => refunds.where((r) => r.status == s).length;

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            backgroundColor: AdminColors.cream,
            appBar: AdminUi.appBar(
              'Refund Management',
              bottom: TabBar(
                labelColor: AdminColors.blushPink,
                unselectedLabelColor: AdminColors.mocha,
                indicatorColor: AdminColors.blushPink,
                tabs: [
                  Tab(text: 'Pending (${count('Pending')})'),
                  Tab(text: 'Approved (${count('Approved')})'),
                  Tab(text: 'Rejected (${count('Rejected')})'),
                ],
              ),
            ),
            floatingActionButton:
                StreamBuilder<List<PaymentTransactionModel>>(
              stream: PaymentRepository.instance.streamAllTransactions(),
              builder: (context, txSnap) => AdminUi.fab(
                'New Refund',
                Icons.add,
                () => _newRefund(txSnap.data ?? const [], refunds),
              ),
            ),
            body: (refSnap.connectionState == ConnectionState.waiting &&
                    !refSnap.hasData)
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AdminColors.blushPink,
                    ),
                  )
                : TabBarView(
                    children: [
                      _tab(refunds, 'Pending'),
                      _tab(refunds, 'Approved'),
                      _tab(refunds, 'Rejected'),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
