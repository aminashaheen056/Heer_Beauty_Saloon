import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../models/salon_settings_model.dart';
import '../../services/appointment_repository.dart';
import '../../services/auth_service.dart';
import '../../services/customer_repository.dart';
import '../../services/salon_settings_repository.dart';
import '../../theme/heer_theme.dart';
import 'payment_reciept.dart';

class PaymentColors {
  static const Color cream = HeerColors.warmCream;
  static const Color blushPink = HeerColors.dustyRose;
  static const Color white = HeerColors.white;
  static const Color mocha = HeerColors.darkMocha;
  static const Color golden = HeerColors.elegantGold;
  static const Color softBeige = HeerColors.softBeige;
}

class PaymentScreen extends StatefulWidget {
  final String serviceId;
  final String serviceName;
  final String serviceCategory;
  final String serviceSubcategory;
  final int durationMinutes;
  final DateTime appointmentDate;
  final TimeOfDay appointmentTime;
  final int amount;
  final String image;
  final String description;
  final String customerPhone;
  final String staffId;
  final String staffUid;
  final String staffName;

  const PaymentScreen({
    super.key,
    this.serviceId = '',
    required this.serviceName,
    this.serviceCategory = 'General',
    this.serviceSubcategory = '',
    this.durationMinutes = 45,
    required this.appointmentDate,
    required this.appointmentTime,
    required this.amount,
    this.image = 'assets/images/salon_lounge.jpg',
    this.description = 'Booked via online payment',
    this.customerPhone = '',
    this.staffId = '',
    this.staffUid = '',
    this.staffName = '',
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String? _selectedPayment;
  bool _isSubmitting = false;

  String _imageForMethod(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('jazz')) return 'assets/images/jazzcash.jpg';
    if (lower.contains('easy')) return 'assets/images/easypaisa.jpg';
    if (lower.contains('card')) return 'assets/images/card.jpg';
    return 'assets/images/cash.jpg';
  }

  Future<void> _confirmPayment(String selectedPayment) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final receiptNumber = 'HEER-${DateTime.now().millisecondsSinceEpoch}';
    final formattedTime = widget.appointmentTime.format(context);
    final user = AuthService.instance.currentUser;

    if (user == null) {
      setState(() => _isSubmitting = false);
      return;
    }

    final customer =
        await CustomerRepository.instance.streamCustomer(user.uid).first;
    final isCash = SalonSettings.isCashMethod(selectedPayment);

    final appointment = AppointmentModel(
      id: '',
      userId: user.uid,
      customerName: customer?.fullName ?? AuthService.instance.displayName,
      customerEmail: customer?.email ?? AuthService.instance.email,
      customerPhone: widget.customerPhone,
      serviceId: widget.serviceId,
      serviceName: widget.serviceName,
      serviceCategory: widget.serviceCategory,
      serviceSubcategory: widget.serviceSubcategory,
      durationMinutes: widget.durationMinutes,
      price: widget.amount.toDouble(),
      paidAmount: isCash ? 0 : widget.amount.toDouble(),
      appointmentDate: widget.appointmentDate,
      appointmentTime: formattedTime,
      appointmentStatus:
          isCash ? AppointmentStatus.pending : AppointmentStatus.upcoming,
      paymentStatus: isCash ? PaymentStatus.pending : PaymentStatus.paid,
      paymentMethod: selectedPayment,
      isConfirmed: !isCash,
      staffId: widget.staffId,
      staffUid: widget.staffUid,
      staffName: widget.staffName,
      description: widget.description,
      image: widget.image,
      receiptNumber: receiptNumber,
    );

    final res = await AppointmentRepository.instance.createAppointment(
      appointment,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!res.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.errorMessage ?? 'Could not save booking.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentReceiptScreen(
          serviceName: widget.serviceName,
          appointmentDate: widget.appointmentDate,
          appointmentTime: widget.appointmentTime,
          amount: widget.amount,
          paymentMethod: selectedPayment,
          receiptNumber: receiptNumber,
        ),
      ),
    );
  }

  String formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaymentColors.cream,
      appBar: AppBar(
        title: const Text(
          'Payment',
          style: TextStyle(
            color: PaymentColors.mocha,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: PaymentColors.cream,
        elevation: 0,
        iconTheme: const IconThemeData(color: PaymentColors.mocha),
      ),
      body: StreamBuilder<SalonSettings>(
        stream: SalonSettingsRepository.instance.streamSettings(),
        builder: (context, snap) {
          final settings = snap.data ?? const SalonSettings();
          final configured = settings.effectivePaymentMethods;
          final methods = configured.isNotEmpty
              ? configured
              : (settings.acceptCash
                  ? const ['Cash at Salon']
                  : SalonSettings.supportedPaymentMethods);
          final selected = (_selectedPayment != null &&
                  methods.contains(_selectedPayment))
              ? _selectedPayment!
              : methods.first;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.asset(
                    'assets/images/salon_interior.png',
                    width: double.infinity,
                    height: 160,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Booking Summary',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: PaymentColors.mocha,
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: PaymentColors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: PaymentColors.softBeige),
                  ),
                  child: Column(
                    children: [
                      detailRow('Service', widget.serviceName),
                      if (widget.staffName.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        detailRow('Beautician', widget.staffName),
                      ],
                      const SizedBox(height: 12),
                      detailRow(
                        'Appointment Date',
                        formatDate(widget.appointmentDate),
                      ),
                      const SizedBox(height: 12),
                      detailRow(
                        'Appointment Time',
                        widget.appointmentTime.format(context),
                      ),
                      const Divider(
                        height: 30,
                        color: PaymentColors.softBeige,
                      ),
                      detailRow(
                        'Total Amount',
                        'Rs. ${widget.amount}',
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Select Payment Method',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: PaymentColors.mocha,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Choose from payment methods enabled by the salon.',
                  style: TextStyle(fontSize: 13, color: PaymentColors.mocha),
                ),
                const SizedBox(height: 16),
                RadioGroup<String>(
                  groupValue: selected,
                  onChanged: (value) {
                    if (value != null) setState(() => _selectedPayment = value);
                  },
                  child: Column(
                    children: methods.map((method) {
                      final isSelected = selected == method;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedPayment = method),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 13),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: PaymentColors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? PaymentColors.blushPink
                                  : PaymentColors.softBeige,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Image.asset(
                                _imageForMethod(method),
                                width: 48,
                                height: 38,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Text(
                                  method,
                                  style: const TextStyle(
                                    color: PaymentColors.mocha,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Radio<String>(
                                value: method,
                                activeColor: PaymentColors.blushPink,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: PaymentColors.softBeige.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Amount to Pay',
                        style: TextStyle(
                          color: PaymentColors.mocha,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Rs. ${widget.amount}',
                        style: const TextStyle(
                          color: PaymentColors.mocha,
                          fontWeight: FontWeight.bold,
                          fontSize: 19,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSubmitting
                        ? null
                        : () => _confirmPayment(selected),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PaymentColors.blushPink,
                      foregroundColor: PaymentColors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Confirm Booking & Payment',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget detailRow(String title, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: PaymentColors.mocha,
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: PaymentColors.mocha,
              fontSize: isTotal ? 18 : 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
