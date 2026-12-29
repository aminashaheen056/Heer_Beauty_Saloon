import 'package:flutter/material.dart';

import '../../models/salon_settings_model.dart';
import '../../theme/heer_theme.dart';
import '../widgets/customer_nav_shell.dart';

class ReceiptColors {
  static const Color cream = HeerColors.warmCream;
  static const Color blushPink = HeerColors.dustyRose;
  static const Color white = Colors.white;
  static const Color mocha = HeerColors.darkMocha;
  static const Color golden = HeerColors.elegantGold;
  static const Color softBeige = HeerColors.softBeige;
}

class PaymentReceiptScreen extends StatelessWidget {
  final String serviceName;
  final DateTime appointmentDate;
  final TimeOfDay appointmentTime;
  final int amount;
  final String paymentMethod;
  final String receiptNumber;

  const PaymentReceiptScreen({
    super.key,
    required this.serviceName,
    required this.appointmentDate,
    required this.appointmentTime,
    required this.amount,
    required this.paymentMethod,
    required this.receiptNumber,
  });

  String formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year}';

  @override
  Widget build(BuildContext context) {
    final bool payAtSalon = SalonSettings.isCashMethod(paymentMethod);

    return Scaffold(
      backgroundColor: ReceiptColors.cream,
      appBar: AppBar(
        title: const Text(
          'Booking Receipt',
          style: TextStyle(
            color: ReceiptColors.mocha,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: ReceiptColors.cream,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 15),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: ReceiptColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: ReceiptColors.softBeige),
              ),
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    height: 90,
                    width: 120,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Booking Receipt',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: ReceiptColors.mocha,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Thank you for choosing HEER Beauty Saloon!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ReceiptColors.mocha,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Divider(color: ReceiptColors.softBeige),
                  const SizedBox(height: 15),
                  receiptRow('Receipt Number', receiptNumber),
                  const SizedBox(height: 15),
                  receiptRow('Service', serviceName),
                  const SizedBox(height: 15),
                  receiptRow('Appointment Date', formatDate(appointmentDate)),
                  const SizedBox(height: 15),
                  receiptRow(
                    'Appointment Time',
                    appointmentTime.format(context),
                  ),
                  const SizedBox(height: 15),
                  receiptRow('Payment Method', paymentMethod),
                  const SizedBox(height: 15),
                  const Divider(color: ReceiptColors.softBeige),
                  const SizedBox(height: 15),
                  receiptRow('Total Amount', 'Rs. $amount', isTotal: true),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: ReceiptColors.softBeige.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'PAYMENT STATUS',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: ReceiptColors.mocha,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          payAtSalon
                              ? 'Payment Due at Salon (Pending)'
                              : 'Payment Recorded (Paid)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: payAtSalon
                                ? HeerColors.warning
                                : HeerColors.success,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'Your beauty journey starts here!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ReceiptColors.mocha,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CustomerNavShell(),
                    ),
                    (route) => false,
                  );
                },
                style: HeerButtons.primary(height: 52, radius: 12),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget receiptRow(String title, String value, {bool isTotal = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: ReceiptColors.mocha,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: ReceiptColors.mocha,
              fontWeight: FontWeight.bold,
              fontSize: isTotal ? 18 : 14,
            ),
          ),
        ),
      ],
    );
  }
}
