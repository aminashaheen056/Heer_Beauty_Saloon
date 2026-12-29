import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../models/customer_model.dart';
import '../../models/payment_models.dart';
import '../../models/salon_settings_model.dart';
import '../../services/customer_repository.dart';
import '../../services/payment_repository.dart';
import '../../services/salon_settings_repository.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';

class ManagePaymentsScreen extends StatefulWidget {
  const ManagePaymentsScreen({super.key});

  @override
  State<ManagePaymentsScreen> createState() => _ManagePaymentsScreenState();
}

class _ManagePaymentsScreenState extends State<ManagePaymentsScreen> {
  Future<void> _markPaid(PaymentTransactionModel t) async {
    final ok = await AdminUi.confirm(
      context,
      title: 'Mark as paid?',
      message:
          'Confirm full payment of ${HeerFormatters.formatPrice(t.amount)} from ${t.customerName} for ${t.serviceName}.',
      confirmText: 'Mark paid',
    );
    if (!ok) return;
    await PaymentRepository.instance.updatePaymentStatus(
      tx: t,
      newStatus: PaymentStatus.paid,
      paidAmount: t.amount,
    );
    if (mounted) {
      AdminUi.snack(context, 'Payment ${t.receiptNumber} marked as paid');
    }
  }

  Future<void> _markPartial(PaymentTransactionModel t) async {
    final formKey = GlobalKey<FormState>();
    final ctrl = TextEditingController(
      text: t.paidAmount > 0 ? '${t.paidAmount}' : '',
    );
    final ok = await AdminUi.formDialog(
      context,
      title: 'Record Partial Payment',
      formKey: formKey,
      fields: (_) => AdminUi.field(
        ctrl,
        'Amount collected so far (max ${HeerFormatters.formatPrice(t.amount)})',
        icon: Icons.payments_outlined,
        keyboardType: TextInputType.number,
        validator: (v) {
          final n = int.tryParse((v ?? '').trim());
          if (n == null || n <= 0) return 'Enter a valid amount';
          if (n >= t.amount) {
            return 'For full amount, use Mark as paid';
          }
          return null;
        },
      ),
    );
    if (!ok) return;
    await PaymentRepository.instance.updatePaymentStatus(
      tx: t,
      newStatus: PaymentStatus.partiallyPaid,
      paidAmount: int.parse(ctrl.text.trim()),
    );
  }

  Future<void> _markFailed(PaymentTransactionModel t) async {
    final ok = await AdminUi.confirm(
      context,
      title: 'Mark as failed?',
      message: 'This payment will be marked as failed / not collected.',
      confirmText: 'Mark failed',
      danger: true,
    );
    if (!ok) return;
    await PaymentRepository.instance.updatePaymentStatus(
      tx: t,
      newStatus: PaymentStatus.failed,
      paidAmount: 0,
    );
  }

  Future<void> _recordPayment(
    List<CustomerModel> customers,
    List<String> paymentMethods,
  ) async {
    if (customers.isEmpty) {
      AdminUi.snack(
        context,
        'No registered customers available.',
        isError: true,
      );
      return;
    }

    final methods = paymentMethods.isEmpty
        ? SalonSettings.supportedPaymentMethods
        : paymentMethods;

    final formKey = GlobalKey<FormState>();
    final service = TextEditingController();
    final totalAmount = TextEditingController();
    final paidAmount = TextEditingController();
    CustomerModel customer = customers.first;
    String method = methods.first;
    String status = PaymentStatus.paid;

    final ok = await AdminUi.formDialog(
      context,
      title: 'Record Payment',
      formKey: formKey,
      fields: (setState) => Column(
        children: [
          AdminUi.dropdown<CustomerModel>(
            value: customer,
            items: customers,
            label: 'Customer',
            icon: Icons.person_outline,
            itemLabel: (c) => '${c.fullName} (${c.email})',
            onChanged: (v) => setState(() => customer = v ?? customer),
          ),
          AdminUi.field(
            service,
            'Service / item',
            icon: Icons.spa_outlined,
            validator: AdminUi.validateRequired,
          ),
          AdminUi.field(
            totalAmount,
            'Total Bill (Rs.)',
            icon: Icons.payments_outlined,
            keyboardType: TextInputType.number,
            validator: AdminUi.validateNumber,
          ),
          AdminUi.dropdown<String>(
            value: status,
            items: const [
              PaymentStatus.paid,
              PaymentStatus.partiallyPaid,
              PaymentStatus.pending,
            ],
            label: 'Payment Status',
            icon: Icons.verified_outlined,
            onChanged: (v) => setState(() => status = v ?? status),
          ),
          if (status == PaymentStatus.partiallyPaid)
            AdminUi.field(
              paidAmount,
              'Paid Amount (Rs.)',
              icon: Icons.attach_money,
              keyboardType: TextInputType.number,
              validator: AdminUi.validateNumber,
            ),
          AdminUi.dropdown<String>(
            value: method,
            items: methods,
            label: 'Payment method',
            icon: Icons.credit_card,
            onChanged: (v) => setState(() => method = v ?? method),
          ),
        ],
      ),
    );

    if (!ok) return;
    final total = int.parse(totalAmount.text.trim());
    final paid = status == PaymentStatus.paid
        ? total
        : (status == PaymentStatus.partiallyPaid
            ? int.parse(paidAmount.text.trim()).clamp(0, total)
            : 0);
    await PaymentRepository.instance.recordTransaction(
      userId: customer.uid,
      customerName: customer.fullName,
      serviceName: service.text.trim(),
      method: method,
      amount: total,
      paidAmount: paid,
      status: status,
    );
    if (mounted) AdminUi.snack(context, 'Payment recorded in Firestore');
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PaymentTransactionModel>>(
      stream: PaymentRepository.instance.streamAllTransactions(),
      builder: (context, snap) {
        final all = snap.data ?? const [];
        final pending = all
            .where((t) =>
                t.status == PaymentStatus.pending ||
                t.status == PaymentStatus.partiallyPaid)
            .toList();
        final today = HeerFormatters.today();
        final todayPaid = all
            .where((t) => HeerFormatters.sameDay(t.date, today))
            .fold<int>(0, (s, t) => s + t.collectedAmount);
        final toCollect =
            pending.fold<int>(0, (s, t) => s + t.outstandingAmount);

        return Scaffold(
          backgroundColor: AdminColors.cream,
          appBar: AdminUi.appBar('Manage Payments'),
          floatingActionButton: StreamBuilder<List<CustomerModel>>(
            stream: CustomerRepository.instance.streamCustomers(),
            builder: (context, custSnap) => StreamBuilder<SalonSettings>(
              stream: SalonSettingsRepository.instance.streamSettings(),
              builder: (context, setSnap) => AdminUi.fab(
                'Record Payment',
                Icons.add_card,
                () => _recordPayment(
                  custSnap.data ?? const [],
                  setSnap.data?.effectivePaymentMethods ?? const [],
                ),
              ),
            ),
          ),
          body: (snap.connectionState == ConnectionState.waiting && !snap.hasData)
              ? const Center(
                  child: CircularProgressIndicator(color: AdminColors.blushPink),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                  children: [
                    AdminUi.statRow(
                      AdminUi.statCard(
                        icon: Icons.hourglass_bottom,
                        label: 'To collect',
                        value: HeerFormatters.formatPrice(toCollect),
                        color: AdminColors.orange,
                      ),
                      AdminUi.statCard(
                        icon: Icons.today,
                        label: 'Collected today',
                        value: HeerFormatters.formatPrice(todayPaid),
                        color: AdminColors.green,
                      ),
                    ),
                    AdminUi.sectionTitle(
                      'Pending & Partial Payments (${pending.length})',
                    ),
                    if (pending.isEmpty)
                      AdminUi.emptyState(
                        'No pending payments right now',
                        icon: Icons.check_circle_outline,
                      )
                    else
                      ...pending.map(
                        (t) => AdminUi.card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          t.serviceName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: AdminColors.mocha,
                                          ),
                                        ),
                                        Text(
                                          t.customerName,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: AdminColors.mocha,
                                          ),
                                        ),
                                        Text(
                                          '${HeerFormatters.shortDate(t.date)}  •  ${t.method}  •  ${t.receiptNumber}',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: AdminColors.mocha
                                                .withValues(alpha: 0.7),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        HeerFormatters.formatPrice(
                                          t.outstandingAmount,
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: AdminColors.mocha,
                                        ),
                                      ),
                                      AdminUi.statusChip(t.status),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                children: [
                                  AdminUi.smallButton(
                                    'Mark as paid',
                                    () => _markPaid(t),
                                    color: AdminColors.green,
                                  ),
                                  AdminUi.smallButton(
                                    'Partial',
                                    () => _markPartial(t),
                                    color: AdminColors.golden,
                                    outlined: true,
                                  ),
                                  AdminUi.smallButton(
                                    'Mark failed',
                                    () => _markFailed(t),
                                    color: AdminColors.red,
                                    outlined: true,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }
}
