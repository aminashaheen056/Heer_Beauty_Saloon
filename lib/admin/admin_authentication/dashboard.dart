import 'package:flutter/material.dart';

import '../../customer/authentication/logout_helper.dart';
import '../../customer/authentication/welcome_screen.dart';
import '../../models/appointment_model.dart';
import '../../models/customer_model.dart';
import '../../models/package_model.dart';
import '../../models/payment_models.dart';
import '../../models/salon_settings_model.dart';
import '../../models/staff_model.dart';
import '../../services/appointment_repository.dart';
import '../../services/auth_service.dart';
import '../../services/customer_repository.dart';
import '../../services/package_repository.dart';
import '../../services/payment_repository.dart';
import '../../services/salon_settings_repository.dart';
import '../../services/staff_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';
import '../appointment_management/all_appointment.dart';
import '../appointment_management/appointments_detail.dart';
import '../appointment_management/manage_appointments.dart';
import '../customer_management/all_customers.dart';
import '../gallery_management/manage_gallery.dart';
import '../gallery_management/manage_offers.dart';
import '../notification/notification_history.dart';
import '../notification/revenue_report_screen.dart';
import '../package_management/manage_packages.dart';
import '../package_management/package_usage_management.dart';
import '../package_management/purchased_packages.dart';
import '../payment_management/all_transactions.dart';
import '../payment_management/finance_dashboard.dart';
import '../payment_management/manage_payments.dart';
import '../payment_management/refund_payement_management.dart';
import '../services_management/manage_Services_catogories.dart';
import '../services_management/manage_services.dart';
import '../setup/owner_setup_screen.dart';
import '../staff_management/all_staff.dart';
import '../staff_management/manage_staff_availability.dart';
import 'audit_logs_screen.dart';
import 'profile.dart';
import 'roles_permissions_screen.dart';
import 'setting.dart';

class _NavItem {
  final String title;
  final IconData icon;
  final Widget Function() page;
  final bool visible;

  const _NavItem(
    this.title,
    this.icon,
    this.page, {
    this.visible = true,
  });
}

class _NavGroup {
  final String label;
  final List<_NavItem> items;

  const _NavGroup(this.label, this.items);
}

class AdminDashboard extends StatefulWidget {
  final String userRole;

  const AdminDashboard({
    super.key,
    this.userRole = UserRoles.owner,
  });

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String get _role => widget.userRole;
  bool get _isOwner => UserRoles.isOwner(_role);
  bool get _isAdminOrOwner => UserRoles.isAdminOrOwner(_role);
  bool get _isStaff => _role == UserRoles.staff;

  void _go(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  List<_NavGroup> _buildNavGroups(RolePermissionsConfig perms) {
    final canAppts = _isOwner || (_isAdminOrOwner && perms.adminManageAppointments) || _isStaff;
    final canCustomers = _isOwner || (_isAdminOrOwner && perms.adminManageCustomers);
    final canStaff = _isOwner || (_isAdminOrOwner && perms.adminManageStaff);
    final canServices = _isOwner || (_isAdminOrOwner && perms.adminManageServices);
    final canPackages = _isOwner || (_isAdminOrOwner && perms.adminManagePackages);
    final canPayments = _isOwner || (_isAdminOrOwner && perms.adminManagePayments);
    final canRefunds = _isOwner || (_isAdminOrOwner && perms.adminManageRefunds);
    final canReports = _isOwner || (_isAdminOrOwner && perms.adminViewReports);
    final canGallery = _isOwner || (_isAdminOrOwner && perms.adminManageGallery);
    final canOffers = _isOwner || (_isAdminOrOwner && perms.adminManageOffers);
    final canNotifs = _isOwner || (_isAdminOrOwner && perms.adminSendNotifications);
    final canSettings = _isOwner || (_isAdminOrOwner && perms.adminManageSettings);
    final canOwnAvail = !_isStaff || perms.staffManageOwnAvailability;

    final all = <_NavGroup>[
      _NavGroup('Operations', [
        _NavItem(
          _isStaff ? 'My Appointments' : 'Appointments',
          Icons.event_note_outlined,
          () => AllAppointmentsScreen(staffOnly: _isStaff),
          visible: canAppts,
        ),
        _NavItem(
          _isStaff ? 'My Schedule' : 'Manage Schedule',
          Icons.edit_calendar_outlined,
          () => ManageAppointmentsScreen(staffOnly: _isStaff),
          visible: canAppts,
        ),
        _NavItem(
          'Customers',
          Icons.people_outline,
          () => const AllCustomersScreen(),
          visible: canCustomers,
        ),
      ]),
      _NavGroup('Catalog & Team', [
        _NavItem(
          'Services & Hierarchy',
          Icons.spa_outlined,
          () => const ManageServicesScreen(),
          visible: canServices,
        ),
        _NavItem(
          'Categories & Subcategories',
          Icons.category_outlined,
          () => const ManageServiceCategoriesScreen(),
          visible: canServices,
        ),
        _NavItem(
          'Staff Management',
          Icons.badge_outlined,
          () => const AllStaffScreen(),
          visible: canStaff,
        ),
        _NavItem(
          _isStaff ? 'My Availability' : 'Staff Availability',
          Icons.schedule_outlined,
          () => ManageStaffAvailabilityScreen(selfOnly: _isStaff),
          visible: _isAdminOrOwner ? canStaff : canOwnAvail,
        ),
      ]),
      _NavGroup('Packages & Finance', [
        _NavItem(
          'Packages & Memberships',
          Icons.card_giftcard_outlined,
          () => const ManagePackagesScreen(),
          visible: canPackages,
        ),
        _NavItem(
          'Purchased Packages',
          Icons.shopping_bag_outlined,
          () => const AdminPurchasedPackagesScreen(),
          visible: canPackages,
        ),
        _NavItem(
          'Package Usage',
          Icons.fact_check_outlined,
          () => const PackageUsageManagementScreen(),
          visible: canPackages,
        ),
        _NavItem(
          'Finance Overview',
          Icons.account_balance_wallet_outlined,
          () => const FinanceDashboardScreen(),
          visible: canPayments,
        ),
        _NavItem(
          'Payments & Transactions',
          Icons.payments_outlined,
          () => const AllTransactionsScreen(),
          visible: canPayments,
        ),
        _NavItem(
          'Collect / Record Payment',
          Icons.add_card_outlined,
          () => const ManagePaymentsScreen(),
          visible: canPayments,
        ),
        _NavItem(
          'Refund Management',
          Icons.assignment_return_outlined,
          () => const RefundManagementScreen(),
          visible: canRefunds,
        ),
        _NavItem(
          'Revenue & Reports',
          Icons.bar_chart_outlined,
          () => const RevenueReportScreen(),
          visible: canReports,
        ),
      ]),
      _NavGroup('Engagement', [
        _NavItem(
          'Beauty Gallery',
          Icons.photo_library_outlined,
          () => const ManageGalleryScreen(),
          visible: canGallery,
        ),
        _NavItem(
          'Offers & Discounts',
          Icons.local_offer_outlined,
          () => const ManageOffersScreen(),
          visible: canOffers,
        ),
        _NavItem(
          'Notifications',
          Icons.notifications_none,
          () => const NotificationHistoryScreen(),
          visible: canNotifs,
        ),
      ]),
      _NavGroup('Administration', [
        _NavItem(
          'Owner Salon Setup',
          Icons.checklist_rtl_outlined,
          () => const OwnerSetupScreen(),
          visible: _isOwner,
        ),
        _NavItem(
          'Roles & Permissions',
          Icons.admin_panel_settings_outlined,
          () => const RolesPermissionsScreen(),
          visible: _isOwner,
        ),
        _NavItem(
          'Salon Settings',
          Icons.settings_outlined,
          () => const AdminSettingsScreen(),
          visible: canSettings,
        ),
        _NavItem(
          'Activity / Audit Logs',
          Icons.history_edu_outlined,
          () => const AuditLogsScreen(),
          visible: _isAdminOrOwner,
        ),
        _NavItem(
          'My Profile',
          Icons.person_outline,
          () => const AdminProfileScreen(),
          visible: true,
        ),
      ]),
    ];

    return all
        .map(
          (g) => _NavGroup(
            g.label,
            g.items.where((i) => i.visible).toList(),
          ),
        )
        .where((g) => g.items.isNotEmpty)
        .toList();
  }

  Widget _buildSidebar({
    required bool isDrawer,
    required List<_NavGroup> navGroups,
  }) {
    final displayName = AuthService.instance.displayName;
    final roleLabel = UserRoles.label(_role);

    return Container(
      width: 272,
      color: Colors.white,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, isDrawer ? 48 : 24, 20, 20),
            decoration: const BoxDecoration(color: AdminColors.mocha),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AdminColors.cream,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Image.asset(
                        'assets/images/logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'HEER SALOON',
                            style: TextStyle(
                              color: AdminColors.cream,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Text(
                            'Management Suite',
                            style: TextStyle(
                              color: AdminColors.softBeige,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AdminColors.golden.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AdminColors.golden.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    '$displayName • $roleLabel',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AdminColors.cream,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              children: [
                ListTile(
                  dense: true,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  tileColor: HeerColors.dustyRose,
                  title: const Text(
                    'Dashboard',
                    style: TextStyle(
                      color: HeerColors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  onTap: () {
                    if (isDrawer) Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 8),
                for (final group in navGroups) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                    child: Text(
                      group.label.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1,
                        fontWeight: FontWeight.bold,
                        color: AdminColors.mocha.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  for (final item in group.items)
                    ListTile(
                      dense: true,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      title: Text(
                        item.title,
                        style: const TextStyle(
                          color: AdminColors.mocha,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        if (isDrawer) Navigator.pop(context);
                        _go(item.page());
                      },
                    ),
                ],
              ],
            ),
          ),
          const Divider(height: 1, color: AdminColors.softBeige),
          ListTile(
            leading: const Icon(Icons.logout, color: AdminColors.red, size: 20),
            title: const Text(
              'Logout',
              style: TextStyle(
                color: AdminColors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () {
              if (isDrawer) Navigator.pop(context);
              confirmLogout(context);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildDashboardBody(BuildContext context, bool isDesktop) {
    final uid = AuthService.instance.uid;
    final apptStream = _isStaff
        ? AppointmentRepository.instance.streamStaffAppointments(staffUid: uid)
        : AppointmentRepository.instance.streamAllAppointments();

    return StreamBuilder<SalonSettings>(
      stream: SalonSettingsRepository.instance.streamSettings(),
      builder: (context, settingsSnap) {
        final settings = settingsSnap.data ?? const SalonSettings();
        return StreamBuilder<List<AppointmentModel>>(
          stream: apptStream,
          builder: (context, apptSnapshot) {
            final appointments = apptSnapshot.data ?? const [];
            final isLoading =
                apptSnapshot.connectionState == ConnectionState.waiting &&
                    !apptSnapshot.hasData;
            final todayKey = HeerFormatters.dateKey(DateTime.now());

            final todayCount =
                appointments.where((a) => a.dateKey == todayKey).length;
            final pendingCount = appointments
                .where((a) => a.appointmentStatus == AppointmentStatus.pending)
                .length;
            final upcomingCount = appointments
                .where((a) => a.appointmentStatus == AppointmentStatus.upcoming)
                .length;
            final completedCount = appointments
                .where((a) => a.appointmentStatus == AppointmentStatus.completed)
                .length;
            final cancelledCount = appointments
                .where((a) => a.appointmentStatus == AppointmentStatus.cancelled)
                .length;

            return StreamBuilder<List<CustomerModel>>(
              stream: _isAdminOrOwner
                  ? CustomerRepository.instance.streamCustomers()
                  : Stream.value(const []),
              builder: (context, customerSnap) {
                final customerCount = (customerSnap.data ?? const []).length;
                return StreamBuilder<List<PaymentTransactionModel>>(
                  stream: _isAdminOrOwner
                      ? PaymentRepository.instance.streamAllTransactions()
                      : Stream.value(const []),
                  builder: (context, txSnap) {
                    final txns = txSnap.data ?? const [];
                    final totalCollectedRevenue = txns.fold<int>(
                      0,
                      (sum, t) => sum + t.collectedAmount,
                    );
                    final pendingPayments = txns.fold<int>(
                      0,
                      (sum, t) => sum + t.outstandingAmount,
                    );

                    return StreamBuilder<List<PurchasedPackageModel>>(
                      stream: _isAdminOrOwner
                          ? PackageRepository.instance
                              .streamAllPurchasedPackages()
                          : Stream.value(const []),
                      builder: (context, pkgSnap) {
                        final activePackagesCount = (pkgSnap.data ?? const [])
                            .where((p) => p.currentStatus == 'Active')
                            .length;

                        return StreamBuilder<List<StaffMemberModel>>(
                          stream: StaffRepository.instance.streamStaff(),
                          builder: (context, staffSnap) {
                            final allStaff = staffSnap.data ?? const [];
                            final activeStaff =
                                allStaff.where((s) => s.active).toList();
                            final availableStaffCount = activeStaff
                                .where((s) => s.onDuty)
                                .length;

                            return SingleChildScrollView(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _headerBanner(settings),
                                  if (_isOwner && !settings.setupCompleted) ...[
                                    const SizedBox(height: 16),
                                    _ownerSetupBanner(),
                                  ],
                                  if (_isAdminOrOwner) ...[
                                    const SizedBox(height: 20),
                                    _sectionHeader('Salon Studio & Catalog'),
                                    _salonStudioSection(isDesktop),
                                  ],
                                  const SizedBox(height: 24),
                                  _sectionHeader('Salon Management'),
                                  _managementQuickAccessGrid(isDesktop),
                                  const SizedBox(height: 26),
                                  _sectionHeader('Business Overview'),
                                  if (isLoading)
                                    const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(32),
                                        child: CircularProgressIndicator(
                                          color: AdminColors.blushPink,
                                        ),
                                      ),
                                    )
                                  else ...[
                                    LayoutBuilder(
                                      builder: (context, constraints) {
                                        final cols = constraints.maxWidth >= 900
                                            ? 3
                                            : (constraints.maxWidth >= 560
                                                ? 2
                                                : 1);
                                        final cards = <Widget>[
                                          if (_isAdminOrOwner)
                                            _kpiCard(
                                              'Total Customers',
                                              '$customerCount',
                                              Icons.people_outline,
                                              AdminColors.blushPink,
                                              onTap: () => _go(
                                                const AllCustomersScreen(),
                                              ),
                                            ),
                                          _kpiCard(
                                            "Today's Appointments",
                                            '$todayCount',
                                            Icons.today_outlined,
                                            AdminColors.golden,
                                            onTap: () => _go(
                                              AllAppointmentsScreen(
                                                staffOnly: _isStaff,
                                              ),
                                            ),
                                          ),
                                          _kpiCard(
                                            'Upcoming Appointments',
                                            '$upcomingCount',
                                            Icons.event_available_outlined,
                                            AdminColors.blue,
                                            onTap: () => _go(
                                              ManageAppointmentsScreen(
                                                staffOnly: _isStaff,
                                              ),
                                            ),
                                          ),
                                          _kpiCard(
                                            'Pending Appointments',
                                            '$pendingCount',
                                            Icons.hourglass_empty_rounded,
                                            AdminColors.orange,
                                            onTap: () => _go(
                                              ManageAppointmentsScreen(
                                                staffOnly: _isStaff,
                                              ),
                                            ),
                                          ),
                                          _kpiCard(
                                            'Completed Appointments',
                                            '$completedCount',
                                            Icons.check_circle_outline,
                                            AdminColors.green,
                                          ),
                                          if (_isAdminOrOwner) ...[
                                            _kpiCard(
                                              'Total Collected Revenue',
                                              HeerFormatters.formatPrice(
                                                totalCollectedRevenue,
                                              ),
                                              Icons
                                                  .account_balance_wallet_outlined,
                                              AdminColors.green,
                                              onTap: () => _go(
                                                const FinanceDashboardScreen(),
                                              ),
                                            ),
                                            _kpiCard(
                                              'Pending Payments',
                                              HeerFormatters.formatPrice(
                                                pendingPayments,
                                              ),
                                              Icons.pending_actions_outlined,
                                              AdminColors.orange,
                                              onTap: () => _go(
                                                const ManagePaymentsScreen(),
                                              ),
                                            ),
                                            _kpiCard(
                                              'Active Packages',
                                              '$activePackagesCount',
                                              Icons.card_giftcard_outlined,
                                              AdminColors.mocha,
                                              onTap: () => _go(
                                                const AdminPurchasedPackagesScreen(),
                                              ),
                                            ),
                                            _kpiCard(
                                              'Staff Availability',
                                              '$availableStaffCount / ${activeStaff.length}',
                                              Icons.badge_outlined,
                                              AdminColors.golden,
                                              onTap: () => _go(
                                                const ManageStaffAvailabilityScreen(),
                                              ),
                                            ),
                                          ],
                                        ];

                                        return GridView.count(
                                          crossAxisCount: cols,
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          mainAxisSpacing: 14,
                                          crossAxisSpacing: 14,
                                          childAspectRatio:
                                              cols == 1 ? 3.2 : 2.1,
                                          children: cards,
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 24),
                                    if (isDesktop)
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            flex: 2,
                                            child: _statusOverviewCard(
                                              totalCount: appointments.length,
                                              pending: pendingCount,
                                              upcoming: upcomingCount,
                                              completed: completedCount,
                                              cancelled: cancelledCount,
                                            ),
                                          ),
                                          const SizedBox(width: 20),
                                          Expanded(
                                            flex: 3,
                                            child: _recentBookingsCard(
                                              appointments,
                                            ),
                                          ),
                                        ],
                                      )
                                    else ...[
                                      _statusOverviewCard(
                                        totalCount: appointments.length,
                                        pending: pendingCount,
                                        upcoming: upcomingCount,
                                        completed: completedCount,
                                        cancelled: cancelledCount,
                                      ),
                                      const SizedBox(height: 20),
                                      _recentBookingsCard(appointments),
                                    ],
                                  ],
                                ],
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: AdminColors.golden,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AdminColors.mocha,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerBanner(SalonSettings settings) {
    final displayName = AuthService.instance.displayName;
    final roleLabel = UserRoles.label(_role);
    final salonLabel = (settings.salonName.isEmpty
            ? 'HEER Beauty Saloon'
            : settings.salonName)
        .toUpperCase();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AdminColors.blushPink,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  salonLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Welcome Back',
                  style: TextStyle(
                    color: AdminColors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  roleLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: const HeerImage(
              'assets/images/salon_lounge.jpg',
              width: 100,
              height: 135,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }

  Widget _salonStudioSection(bool isDesktop) {
    final quickCategories = <({String title, String image, String subtitle})>[
      (
        title: 'Hair',
        image: 'assets/images/hair_styling.jpg',
        subtitle: 'Cuts, Styling & Color',
      ),
      (
        title: 'Makeup',
        image: 'assets/images/makeup_bridal.jpg',
        subtitle: 'Bridal & Party Glam',
      ),
      (
        title: 'Skin Care',
        image: 'assets/images/facial_hydrafacial.jpg',
        subtitle: 'Facials & Treatments',
      ),
      (
        title: 'Mehndi',
        image: 'assets/images/mehndi_bridal.jpg',
        subtitle: 'Bridal & Arabic Art',
      ),
      (
        title: 'Hands & Feet',
        image: 'assets/images/nails_manicure.jpg',
        subtitle: 'Manicure & Pedicure',
      ),
      (
        title: 'Threading',
        image: 'assets/images/threading_eyebrows.jpg',
        subtitle: 'Brows & Precision Care',
      ),
    ];

    final interiorCard = Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AdminColors.softBeige),
        boxShadow: [
          BoxShadow(
            color: AdminColors.mocha.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: Stack(
              children: [
                Image.asset(
                  'assets/images/salon_interior.png',
                  height: 170,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Image.asset(
                    'assets/images/salon_lounge.jpg',
                    height: 170,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AdminColors.mocha.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'HEER Salon Studio',
                      style: TextStyle(
                        color: AdminColors.cream,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Services & Packages',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AdminColors.mocha,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Manage your salon menu, pricing, durations, and curated bridal or membership packages.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AdminColors.mocha.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    ElevatedButton(
                      onPressed: () => _go(const ManageServicesScreen()),
                      style: HeerButtons.primary(height: 42, radius: 10),
                      child: const Text('Manage Services'),
                    ),
                    ElevatedButton(
                      onPressed: () => _go(const ManagePackagesScreen()),
                      style: HeerButtons.secondary(height: 42, radius: 10),
                      child: const Text('Packages'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final categoriesGrid = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AdminColors.softBeige),
        boxShadow: [
          BoxShadow(
            color: AdminColors.mocha.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Service Categories',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AdminColors.mocha,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => _go(const ManageServiceCategoriesScreen()),
                child: const Text('Manage All'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 520 ? 3 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: quickCategories.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.32,
                ),
                itemBuilder: (context, index) {
                  final cat = quickCategories[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _go(const ManageServicesScreen()),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            cat.image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: AdminColors.softBeige,
                              child: const Icon(
                                Icons.spa_outlined,
                                color: AdminColors.mocha,
                              ),
                            ),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  AdminColors.mocha.withValues(alpha: 0.82),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            left: 10,
                            right: 10,
                            bottom: 8,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  cat.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AdminColors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.5,
                                  ),
                                ),
                                Text(
                                  cat.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AdminColors.cream,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: interiorCard),
          const SizedBox(width: 20),
          Expanded(flex: 3, child: categoriesGrid),
        ],
      );
    }

    return Column(
      children: [
        interiorCard,
        const SizedBox(height: 16),
        categoriesGrid,
      ],
    );
  }

  Widget _managementQuickAccessGrid(bool isDesktop) {
    final modules = <({
      String title,
      String subtitle,
      IconData icon,
      Color accent,
      VoidCallback onTap,
    })>[
      (
        title: _isStaff ? 'My Appointments' : 'Appointments Management',
        subtitle: _isStaff
            ? 'View assigned bookings & schedule'
            : 'Manage bookings & schedules',
        icon: Icons.event_note_outlined,
        accent: AdminColors.blushPink,
        onTap: () => _go(AllAppointmentsScreen(staffOnly: _isStaff)),
      ),
      (
        title: _isStaff ? 'My Availability' : 'Staff Management',
        subtitle: _isStaff
            ? 'Update your working hours'
            : 'Beauticians, roles & availability',
        icon: Icons.badge_outlined,
        accent: AdminColors.golden,
        onTap: () => _go(
          _isStaff
              ? const ManageStaffAvailabilityScreen(selfOnly: true)
              : const AllStaffScreen(),
        ),
      ),
      if (_isAdminOrOwner) ...[
        (
          title: 'Customer Management',
          subtitle: 'Client profiles & history',
          icon: Icons.people_outline,
          accent: AdminColors.blue,
          onTap: () => _go(const AllCustomersScreen()),
        ),
        (
          title: 'Packages & Offers',
          subtitle: 'Promotions & active offers',
          icon: Icons.local_offer_outlined,
          accent: AdminColors.blushPink,
          onTap: () => _go(const ManageOffersScreen()),
        ),
        (
          title: 'Payments & Transactions',
          subtitle: 'Finance overview & collections',
          icon: Icons.payments_outlined,
          accent: AdminColors.green,
          onTap: () => _go(const FinanceDashboardScreen()),
        ),
        (
          title: 'Gallery Management',
          subtitle: 'Portfolio photos & showcase',
          icon: Icons.photo_library_outlined,
          accent: AdminColors.golden,
          onTap: () => _go(const ManageGalleryScreen()),
        ),
        (
          title: 'Reports & Analytics',
          subtitle: 'Revenue & performance insights',
          icon: Icons.bar_chart_outlined,
          accent: AdminColors.mocha,
          onTap: () => _go(const RevenueReportScreen()),
        ),
      ],
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 900
            ? 3
            : (constraints.maxWidth >= 560 ? 2 : 1);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: modules.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: cols == 1 ? 3.9 : 2.6,
          ),
          itemBuilder: (context, i) {
            final m = modules[i];
            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: m.onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AdminColors.softBeige),
                  boxShadow: [
                    BoxShadow(
                      color: AdminColors.mocha.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 36,
                      decoration: BoxDecoration(
                        color: m.accent,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: AdminColors.mocha,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            m.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AdminColors.mocha.withValues(alpha: 0.68),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _ownerSetupBanner() {
    return AdminUi.card(
      margin: EdgeInsets.zero,
      onTap: () => _go(const OwnerSetupScreen()),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AdminColors.golden.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.checklist_rtl,
              color: AdminColors.golden,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Complete Initial Salon Setup',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AdminColors.mocha,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Configure salon info, hours, service categories, staff, payment methods & policies.',
                  style: TextStyle(fontSize: 12.5, color: AdminColors.mutedBrown),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16, color: AdminColors.mocha),
        ],
      ),
    );
  }

  Widget _kpiCard(
    String title,
    String value,
    IconData icon,
    Color accent, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AdminColors.softBeige),
          boxShadow: [
            BoxShadow(
              color: AdminColors.mocha.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 3.5,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AdminColors.mocha,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                color: AdminColors.mocha.withValues(alpha: 0.68),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusOverviewCard({
    required int totalCount,
    required int pending,
    required int upcoming,
    required int completed,
    required int cancelled,
  }) {
    Widget bar(String label, int count, Color color) {
      final ratio = totalCount == 0 ? 0.0 : count / totalCount;
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AdminColors.mocha,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Text(
                  '$count (${(ratio * 100).round()}%)',
                  style: TextStyle(
                    color: AdminColors.mocha.withValues(alpha: 0.7),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor: AdminColors.cream,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AdminColors.softBeige),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Appointment Status Overview',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AdminColors.mocha,
            ),
          ),
          const SizedBox(height: 16),
          bar('Pending', pending, AdminColors.orange),
          bar('Upcoming', upcoming, AdminColors.blue),
          bar('Completed', completed, AdminColors.green),
          bar('Cancelled', cancelled, AdminColors.red),
        ],
      ),
    );
  }

  Widget _recentBookingsCard(List<AppointmentModel> appointments) {
    final recent = appointments.take(6).toList();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AdminColors.softBeige),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _isStaff ? 'My Assigned Bookings' : 'Recent Bookings',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AdminColors.mocha,
                ),
              ),
              TextButton(
                onPressed: () =>
                    _go(AllAppointmentsScreen(staffOnly: _isStaff)),
                child: const Text(
                  'See All',
                  style: TextStyle(color: AdminColors.golden),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (recent.isEmpty)
            AdminUi.emptyState(
              'No appointments yet',
              subtitle: _isStaff
                  ? 'Assigned customer bookings will appear here automatically.'
                  : 'New customer bookings from Firestore will appear here.',
              icon: Icons.event_available_outlined,
              action: OutlinedButton(
                onPressed: () =>
                    _go(AllAppointmentsScreen(staffOnly: _isStaff)),
                style: HeerButtons.outlined(height: 42, radius: 10),
                child: Text(_isStaff ? 'Open My Schedule' : 'View Appointments'),
              ),
            )
          else
            for (final item in recent)
              ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => _go(
                  AppointmentsDetailScreen(
                    appointment: item,
                    staffOnly: _isStaff,
                  ),
                ),
                title: Text(
                  '${item.serviceName} • ${item.customerName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AdminColors.mocha,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  _isStaff
                      ? '${item.dateKey} • ${item.appointmentTime}'
                      : '${item.dateKey} • ${item.appointmentTime} • ${HeerFormatters.formatPrice(item.price)}',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AdminColors.mocha.withValues(alpha: 0.7),
                  ),
                ),
                trailing: AdminUi.statusChip(item.appointmentStatus),
              ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!UserRoles.isStaffOrAbove(_role)) {
      return Scaffold(
        backgroundColor: AdminColors.cream,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AdminUi.card(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 56,
                      color: AdminColors.red,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Access Denied',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AdminColors.mocha,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Only authorized Owner, Admin/Manager, or Staff accounts can access the management panel.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.45,
                        color: AdminColors.mocha.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (_) => const WelcomeScreen(),
                          ),
                          (route) => false,
                        );
                      },
                      style: HeerButtons.primary(height: 46, radius: 12),
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: const Text('Return to Welcome Screen'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return StreamBuilder<RolePermissionsConfig>(
      stream: SalonSettingsRepository.instance.streamPermissions(),
      builder: (context, permSnap) {
        final perms = permSnap.data ?? const RolePermissionsConfig();
        final navGroups = _buildNavGroups(perms);

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 900;

            if (isDesktop) {
              return Scaffold(
                backgroundColor: AdminColors.cream,
                body: Row(
                  children: [
                    _buildSidebar(isDrawer: false, navGroups: navGroups),
                    const VerticalDivider(
                      width: 1,
                      color: AdminColors.softBeige,
                    ),
                    Expanded(child: _buildDashboardBody(context, true)),
                  ],
                ),
              );
            }

            return Scaffold(
              backgroundColor: AdminColors.cream,
              appBar: AdminUi.appBar(
                'HEER Management',
                actions: [
                  if (_isOwner)
                    IconButton(
                      tooltip: 'Owner Setup',
                      icon: const Icon(
                        Icons.checklist_rtl,
                        color: AdminColors.mocha,
                      ),
                      onPressed: () => _go(const OwnerSetupScreen()),
                    ),
                ],
              ),
              drawer: Drawer(
                child: _buildSidebar(isDrawer: true, navGroups: navGroups),
              ),
              body: _buildDashboardBody(context, false),
            );
          },
        );
      },
    );
  }
}
