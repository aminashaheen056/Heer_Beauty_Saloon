import 'package:flutter/material.dart';

import '../../models/gallery_offer_notification_models.dart';
import '../../models/package_model.dart';
import '../../models/salon_settings_model.dart';
import '../../models/service_models.dart';
import '../../models/staff_model.dart';
import '../../services/category_repository.dart';
import '../../services/gallery_repository.dart';
import '../../services/offer_repository.dart';
import '../../services/package_repository.dart';
import '../../services/salon_settings_repository.dart';
import '../../services/service_repository.dart';
import '../../services/staff_repository.dart';
import '../admin_authentication/setting.dart';
import '../admin_theme.dart';
import '../gallery_management/manage_gallery.dart';
import '../gallery_management/manage_offers.dart';
import '../package_management/manage_packages.dart';
import '../staff_management/all_staff.dart';
import '../services_management/manage_Services_catogories.dart';
import '../services_management/manage_services.dart';

/// Owner-only 14-point first-time salon setup & configuration checklist.
class OwnerSetupScreen extends StatefulWidget {
  const OwnerSetupScreen({super.key});

  @override
  State<OwnerSetupScreen> createState() => _OwnerSetupScreenState();
}

class _OwnerSetupScreenState extends State<OwnerSetupScreen> {
  Future<void> _configureSalonInfo(SalonSettings current) async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: current.salonName);
    final tagline = TextEditingController(text: current.tagline);
    final desc = TextEditingController(text: current.description);

    final ok = await AdminUi.formDialog(
      context,
      title: '1. Salon Information',
      formKey: formKey,
      fields: (_) => Column(
        children: [
          AdminUi.field(
            name,
            'Salon Name',
            icon: Icons.storefront,
            validator: AdminUi.validateRequired,
          ),
          AdminUi.field(
            tagline,
            'Tagline',
            icon: Icons.auto_awesome_outlined,
          ),
          AdminUi.field(
            desc,
            'About Salon',
            icon: Icons.notes,
            maxLines: 3,
          ),
        ],
      ),
    );
    if (!ok) return;
    await SalonSettingsRepository.instance.saveSettings(
      current.copyWith(
        salonName: name.text.trim(),
        tagline: tagline.text.trim(),
        description: desc.text.trim(),
        configuredInfo: true,
      ),
      auditSummary: 'Configured salon information',
    );
  }

  Future<void> _configureContact(SalonSettings current) async {
    final formKey = GlobalKey<FormState>();
    final phone = TextEditingController(text: current.phone);
    final email = TextEditingController(text: current.email);
    final address = TextEditingController(text: current.address);

    final ok = await AdminUi.formDialog(
      context,
      title: '2. Contact & Address',
      formKey: formKey,
      fields: (_) => Column(
        children: [
          AdminUi.field(
            phone,
            'Salon Phone',
            icon: Icons.phone,
            keyboardType: TextInputType.phone,
            validator: AdminUi.validateRequired,
          ),
          AdminUi.field(
            email,
            'Salon Email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: AdminUi.validateEmail,
          ),
          AdminUi.field(
            address,
            'Full Salon Address',
            icon: Icons.location_on_outlined,
            maxLines: 2,
            validator: AdminUi.validateRequired,
          ),
        ],
      ),
    );
    if (!ok) return;
    await SalonSettingsRepository.instance.saveSettings(
      current.copyWith(
        phone: phone.text.trim(),
        email: email.text.trim(),
        address: address.text.trim(),
        configuredContact: true,
      ),
      auditSummary: 'Configured salon contact & address',
    );
  }

  Future<void> _configureHours(SalonSettings current) async {
    String open = current.openingTime;
    String close = current.closingTime;
    final formKey = GlobalKey<FormState>();

    final ok = await AdminUi.formDialog(
      context,
      title: '3. Opening & Closing Hours',
      formKey: formKey,
      fields: (setState) => Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () async {
                final t = await AdminUi.pickTime(context, open);
                if (t != null) setState(() => open = t);
              },
              icon: const Icon(Icons.wb_sunny_outlined, size: 16),
              label: Text('Open: $open'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () async {
                final t = await AdminUi.pickTime(context, close);
                if (t != null) setState(() => close = t);
              },
              icon: const Icon(Icons.nights_stay_outlined, size: 16),
              label: Text('Close: $close'),
            ),
          ),
        ],
      ),
    );
    if (!ok) return;
    await SalonSettingsRepository.instance.saveSettings(
      current.copyWith(
        openingTime: open,
        closingTime: close,
        configuredHours: true,
      ),
      auditSummary: 'Configured business hours ($open - $close)',
    );
  }

  Future<void> _configureWorkingDays(SalonSettings current) async {
    final days = Set<String>.from(
      current.workingDays.isEmpty
          ? ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
          : current.workingDays,
    );
    final holidays = List<String>.from(current.holidays);
    final formKey = GlobalKey<FormState>();

    final ok = await AdminUi.formDialog(
      context,
      title: '4. Working Days & Holidays',
      formKey: formKey,
      fields: (setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Open Days',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AdminColors.mocha,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: SalonSettings.allWeekDays.map((d) {
              final sel = days.contains(d);
              return FilterChip(
                label: Text(d),
                selected: sel,
                showCheckmark: false,
                selectedColor: AdminColors.blushPink,
                labelStyle: TextStyle(
                  color: sel ? Colors.white : AdminColors.mocha,
                ),
                onSelected: (v) => setState(() {
                  if (v) {
                    days.add(d);
                  } else {
                    days.remove(d);
                  }
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Holidays',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AdminColors.mocha,
                ),
              ),
              TextButton.icon(
                onPressed: () async {
                  final picked = await AdminUi.pickDate(
                    context,
                    DateTime.now(),
                    first: DateTime.now(),
                  );
                  if (picked == null) return;
                  final iso =
                      '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                  if (!holidays.contains(iso)) {
                    setState(() => holidays.add(iso));
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Holiday'),
              ),
            ],
          ),
          if (holidays.isEmpty)
            const Text(
              'No holidays added.',
              style: TextStyle(fontSize: 12, color: AdminColors.mutedBrown),
            )
          else
            Wrap(
              spacing: 6,
              children: holidays
                  .map(
                    (h) => Chip(
                      label: Text(h),
                      onDeleted: () => setState(() => holidays.remove(h)),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
    if (!ok) return;
    await SalonSettingsRepository.instance.saveSettings(
      current.copyWith(
        workingDays: SalonSettings.allWeekDays.where(days.contains).toList(),
        holidays: holidays,
        configuredWorkingDays: days.isNotEmpty,
      ),
      auditSummary: 'Configured working days & holidays',
    );
  }

  Future<void> _configurePaymentMethods(SalonSettings current) async {
    final selected = Set<String>.from(
      current.paymentMethods.isEmpty
          ? ['Cash at Salon']
          : current.paymentMethods,
    );
    bool acceptCash = current.acceptCash;
    final formKey = GlobalKey<FormState>();

    final ok = await AdminUi.formDialog(
      context,
      title: '11. Payment Methods',
      formKey: formKey,
      fields: (setState) => Column(
        children: [
          for (final m in SalonSettings.supportedPaymentMethods)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: AdminColors.blushPink,
              title: Text(m),
              value: selected.contains(m),
              onChanged: (v) => setState(() {
                if (v == true) {
                  selected.add(m);
                } else {
                  selected.remove(m);
                }
              }),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Accept Cash at Salon'),
            value: acceptCash,
            activeTrackColor: AdminColors.blushPink,
            onChanged: (v) => setState(() => acceptCash = v),
          ),
        ],
      ),
    );
    if (!ok) return;
    await SalonSettingsRepository.instance.saveSettings(
      current.copyWith(
        paymentMethods: selected.toList(),
        acceptCash: acceptCash,
        configuredPayments: selected.isNotEmpty,
      ),
      auditSummary: 'Configured accepted payment methods',
    );
  }

  Future<void> _configurePolicies(SalonSettings current) async {
    final formKey = GlobalKey<FormState>();
    final cancelHours =
        TextEditingController(text: '${current.cancellationWindowHours}');
    final advanceDays =
        TextEditingController(text: '${current.advanceBookingDays}');
    final notes = TextEditingController(text: current.bookingPolicyNotes);
    bool onlineBooking = current.onlineBookingEnabled;
    bool autoConfirm = current.autoConfirmAppointments;

    final ok = await AdminUi.formDialog(
      context,
      title: '14. Booking Policies',
      formKey: formKey,
      fields: (setState) => Column(
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Enable Online Booking'),
            value: onlineBooking,
            activeTrackColor: AdminColors.blushPink,
            onChanged: (v) => setState(() => onlineBooking = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Auto-Confirm Bookings'),
            value: autoConfirm,
            activeTrackColor: AdminColors.blushPink,
            onChanged: (v) => setState(() => autoConfirm = v),
          ),
          AdminUi.field(
            cancelHours,
            'Cancellation notice (hours)',
            icon: Icons.timer_outlined,
            keyboardType: TextInputType.number,
            validator: AdminUi.validateNumber,
          ),
          AdminUi.field(
            advanceDays,
            'Max advance booking (days)',
            icon: Icons.calendar_month_outlined,
            keyboardType: TextInputType.number,
            validator: AdminUi.validateNumber,
          ),
          AdminUi.field(
            notes,
            'Booking Policy Terms',
            icon: Icons.policy_outlined,
            maxLines: 3,
          ),
        ],
      ),
    );
    if (!ok) return;
    await SalonSettingsRepository.instance.saveSettings(
      current.copyWith(
        onlineBookingEnabled: onlineBooking,
        autoConfirmAppointments: autoConfirm,
        cancellationWindowHours: int.parse(cancelHours.text.trim()),
        advanceBookingDays: int.parse(advanceDays.text.trim()),
        bookingPolicyNotes: notes.text.trim(),
        configuredPolicies: true,
      ),
      auditSummary: 'Configured booking policies',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar(
        'Owner Salon Setup',
        actions: [
          IconButton(
            tooltip: 'Full Salon Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminSettingsScreen()),
            ),
          ),
        ],
      ),
      body: StreamBuilder<SalonSettings>(
        stream: SalonSettingsRepository.instance.streamSettings(),
        builder: (context, settingsSnap) {
          final settings = settingsSnap.data ?? const SalonSettings();
          return StreamBuilder<List<ServiceCategoryModel>>(
            stream: CategoryRepository.instance.streamCategories(),
            builder: (context, catSnap) =>
                StreamBuilder<List<ServiceSubcategoryModel>>(
              stream: CategoryRepository.instance.streamSubcategories(),
              builder: (context, subSnap) =>
                  StreamBuilder<List<ServiceItemModel>>(
                stream: ServiceRepository.instance.streamServices(),
                builder: (context, svcSnap) =>
                    StreamBuilder<List<StaffMemberModel>>(
                  stream: StaffRepository.instance.streamStaff(),
                  builder: (context, staffSnap) =>
                      StreamBuilder<List<PackageModel>>(
                    stream: PackageRepository.instance.streamPackages(),
                    builder: (context, pkgSnap) =>
                        StreamBuilder<List<OfferItemModel>>(
                      stream: OfferRepository.instance.streamOffers(),
                      builder: (context, offerSnap) =>
                          StreamBuilder<List<GalleryItemModel>>(
                        stream: GalleryRepository.instance.streamGallery(),
                        builder: (context, galSnap) {
                          final cats = catSnap.data ?? const [];
                          final subs = subSnap.data ?? const [];
                          final svcs = svcSnap.data ?? const [];
                          final staff = staffSnap.data ?? const [];
                          final pkgs = pkgSnap.data ?? const [];
                          final offers = offerSnap.data ?? const [];
                          final gallery = galSnap.data ?? const [];

                          final hasPricesAndDurations = svcs.isNotEmpty &&
                              svcs.every((s) => s.price > 0 && s.durationMinutes > 0);

                          final steps = <_SetupStep>[
                            _SetupStep(
                              1,
                              'Salon Information',
                              settings.configuredInfo &&
                                  settings.salonName.isNotEmpty,
                              settings.salonName,
                              () => _configureSalonInfo(settings),
                            ),
                            _SetupStep(
                              2,
                              'Contact Information & Address',
                              settings.configuredContact &&
                                  settings.phone.isNotEmpty &&
                                  settings.address.isNotEmpty,
                              settings.phone.isEmpty
                                  ? 'Phone, email & address missing'
                                  : '${settings.phone} • ${settings.address}',
                              () => _configureContact(settings),
                            ),
                            _SetupStep(
                              3,
                              'Business Opening & Closing Hours',
                              settings.configuredHours,
                              '${settings.openingTime} – ${settings.closingTime}',
                              () => _configureHours(settings),
                            ),
                            _SetupStep(
                              4,
                              'Working Days & Holidays',
                              settings.configuredWorkingDays &&
                                  settings.workingDays.isNotEmpty,
                              settings.workingDays.isEmpty
                                  ? 'Not configured'
                                  : settings.workingDays.join(', '),
                              () => _configureWorkingDays(settings),
                            ),
                            _SetupStep(
                              5,
                              'Main Service Categories',
                              cats.isNotEmpty,
                              '${cats.length} category(ies)',
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const ManageServiceCategoriesScreen(),
                                ),
                              ),
                            ),
                            _SetupStep(
                              6,
                              'Service Subcategories',
                              subs.isNotEmpty,
                              '${subs.length} subcategory(ies)',
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const ManageServiceCategoriesScreen(),
                                ),
                              ),
                            ),
                            _SetupStep(
                              7,
                              'Individual Salon Services',
                              svcs.isNotEmpty,
                              '${svcs.length} service(s)',
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ManageServicesScreen(),
                                ),
                              ),
                            ),
                            _SetupStep(
                              8,
                              'Service Prices & Durations',
                              hasPricesAndDurations,
                              hasPricesAndDurations
                                  ? 'All ${svcs.length} services priced'
                                  : 'Add priced services',
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ManageServicesScreen(),
                                ),
                              ),
                            ),
                            _SetupStep(
                              9,
                              'Staff Members & Roles',
                              staff.isNotEmpty,
                              '${staff.length} staff member(s)',
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AllStaffScreen(),
                                ),
                              ),
                            ),
                            _SetupStep(
                              10,
                              'Packages & Memberships',
                              pkgs.isNotEmpty,
                              '${pkgs.length} package(s)',
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ManagePackagesScreen(),
                                ),
                              ),
                            ),
                            _SetupStep(
                              11,
                              'Payment Methods',
                              settings.configuredPayments &&
                                  settings.paymentMethods.isNotEmpty,
                              settings.paymentMethods.isEmpty
                                  ? 'Not configured'
                                  : settings.paymentMethods.join(', '),
                              () => _configurePaymentMethods(settings),
                            ),
                            _SetupStep(
                              12,
                              'Offers & Discounts',
                              offers.isNotEmpty,
                              '${offers.length} offer(s)',
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ManageOffersScreen(),
                                ),
                              ),
                            ),
                            _SetupStep(
                              13,
                              'Gallery Images',
                              gallery.isNotEmpty,
                              '${gallery.length} image(s)',
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ManageGalleryScreen(),
                                ),
                              ),
                            ),
                            _SetupStep(
                              14,
                              'Booking Policies',
                              settings.configuredPolicies,
                              settings.configuredPolicies
                                  ? '${settings.cancellationWindowHours}h cancel notice • ${settings.advanceBookingDays}d advance'
                                  : 'Configure booking rules',
                              () => _configurePolicies(settings),
                            ),
                          ];

                          final doneCount = steps.where((s) => s.done).length;
                          final ratio = doneCount / steps.length;

                          return ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              AdminUi.card(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Salon Setup Progress: $doneCount / ${steps.length}',
                                            style: const TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.bold,
                                              color: AdminColors.mocha,
                                            ),
                                          ),
                                        ),
                                        AdminUi.statusChip(
                                          doneCount == steps.length
                                              ? 'Complete'
                                              : 'In Progress',
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: LinearProgressIndicator(
                                        value: ratio,
                                        minHeight: 10,
                                        backgroundColor: AdminColors.softBeige,
                                        color: doneCount == steps.length
                                            ? AdminColors.green
                                            : AdminColors.blushPink,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Configure your salon manually step by step. Empty collections will not be pre-filled automatically.',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: AdminColors.mocha
                                            .withValues(alpha: 0.75),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              for (final step in steps)
                                AdminUi.card(
                                  onTap: step.onTap,
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 18,
                                        backgroundColor: step.done
                                            ? AdminColors.green
                                                .withValues(alpha: 0.15)
                                            : AdminColors.orange
                                                .withValues(alpha: 0.15),
                                        child: Icon(
                                          step.done
                                              ? Icons.check
                                              : Icons.priority_high,
                                          size: 18,
                                          color: step.done
                                              ? AdminColors.green
                                              : AdminColors.orange,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${step.number}. ${step.title}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: AdminColors.mocha,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              step.subtitle.isEmpty
                                                  ? 'Incomplete'
                                                  : step.subtitle,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: step.done
                                                    ? AdminColors.mocha
                                                        .withValues(alpha: 0.75)
                                                    : AdminColors.orange,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right,
                                        color: AdminColors.mocha,
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 8),
                              AdminUi.primaryButton(
                                settings.setupCompleted
                                    ? 'SETUP MARKED COMPLETE'
                                    : 'MARK INITIAL SETUP COMPLETE',
                                () async {
                                  await SalonSettingsRepository.instance
                                      .saveSettings(
                                    settings.copyWith(setupCompleted: true),
                                    auditSummary:
                                        'Owner marked initial setup complete ($doneCount/${steps.length})',
                                  );
                                  if (context.mounted) {
                                    AdminUi.snack(
                                      context,
                                      'Salon setup status saved',
                                    );
                                  }
                                },
                                icon: Icons.verified_outlined,
                                color: settings.setupCompleted
                                    ? AdminColors.green
                                    : AdminColors.blushPink,
                              ),
                              const SizedBox(height: 20),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SetupStep {
  final int number;
  final String title;
  final bool done;
  final String subtitle;
  final VoidCallback onTap;

  _SetupStep(this.number, this.title, this.done, this.subtitle, this.onTap);
}
