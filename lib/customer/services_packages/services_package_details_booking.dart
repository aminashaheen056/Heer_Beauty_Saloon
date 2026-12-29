import 'package:flutter/material.dart';

import '../../models/package_model.dart';
import '../../models/salon_settings_model.dart';
import '../../services/auth_service.dart';
import '../../services/customer_repository.dart';
import '../../services/package_repository.dart';
import '../../services/salon_settings_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';
import 'purchased_packages.dart';

class PackageDetailsBookingScreen extends StatefulWidget {
  final PackageModel package;

  const PackageDetailsBookingScreen({super.key, required this.package});

  @override
  State<PackageDetailsBookingScreen> createState() =>
      _PackageDetailsBookingScreenState();
}

class _PackageDetailsBookingScreenState
    extends State<PackageDetailsBookingScreen> {
  bool _saving = false;

  Future<void> _bookPackage(
    BuildContext context,
    List<String> paymentMethods,
  ) async {
    final user = AuthService.instance.currentUser;
    if (user == null) return;

    final methods = paymentMethods.isEmpty
        ? const ['Cash at Salon']
        : paymentMethods;
    String selectedMethod = methods.first;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: HeerColors.warmCream,
          title: const Text(
            'Confirm Package',
            style: TextStyle(
              color: HeerColors.darkMocha,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Purchase ${widget.package.name} (${HeerFormatters.formatPrice(widget.package.price)})?',
                style: const TextStyle(color: HeerColors.darkMocha),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedMethod,
                items: methods
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => selectedMethod = v);
                },
                decoration: const InputDecoration(labelText: 'Payment Method'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: HeerColors.darkMocha),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: HeerButtons.primary(height: 42, radius: 10),
              child: const Text('Confirm'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _saving = true);

    final customer =
        await CustomerRepository.instance.streamCustomer(user.uid).first;
    final isCash = SalonSettings.isCashMethod(selectedMethod);
    final res = await PackageRepository.instance.purchasePackage(
      userId: user.uid,
      customerName: customer?.fullName ?? AuthService.instance.displayName,
      customerEmail: customer?.email ?? AuthService.instance.email,
      package: widget.package,
      paymentMethod: selectedMethod,
      markPaidImmediately: !isCash,
    );

    if (!mounted || !context.mounted) return;
    setState(() => _saving = false);

    if (!res.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.errorMessage ?? 'Could not purchase package.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const PurchasedPackagesScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pkg = widget.package;

    return Scaffold(
      backgroundColor: HeerColors.warmCream,
      appBar: AppBar(
        title: const Text(
          'Package Details',
          style: TextStyle(
            color: HeerColors.darkMocha,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: HeerColors.warmCream,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: HeerColors.darkMocha),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: HeerImage(
                pkg.imageUrl,
                width: double.infinity,
                height: 220,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              pkg.name,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: HeerColors.darkMocha,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              pkg.description,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Package Price',
                        style: TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        HeerFormatters.formatPrice(pkg.price),
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: HeerColors.darkMocha,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Validity',
                        style: TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${pkg.validityDays} Days',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: HeerColors.darkMocha,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Included Services',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: HeerColors.darkMocha,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: pkg.services.isEmpty
                  ? const Text('Services configured at salon.')
                  : Column(
                      children: pkg.services.map((service) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: HeerColors.elegantGold,
                                size: 19,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  service,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: HeerColors.darkMocha,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 25),
            StreamBuilder<SalonSettings>(
              stream: SalonSettingsRepository.instance.streamSettings(),
              builder: (context, setSnap) => SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving
                      ? null
                      : () => _bookPackage(
                            context,
                            setSnap.data?.effectivePaymentMethods ?? const [],
                          ),
                  style: HeerButtons.primary(height: 52, radius: 12),
                  child: Text(_saving ? 'BOOKING...' : 'Book This Package'),
                ),
              ),
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}
