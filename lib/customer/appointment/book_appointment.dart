import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../models/salon_settings_model.dart';
import '../../models/service_models.dart';
import '../../models/staff_model.dart';
import '../../services/appointment_repository.dart';
import '../../services/auth_service.dart';
import '../../services/category_repository.dart';
import '../../services/customer_repository.dart';
import '../../services/salon_settings_repository.dart';
import '../../services/service_repository.dart';
import '../../services/staff_repository.dart';
import '../../theme/heer_theme.dart';
import '../../utils/formatters.dart';
import '../finance/payment.dart';

class SalonColors {
  static const Color cream = HeerColors.warmCream;
  static const Color blushPink = HeerColors.dustyRose;
  static const Color white = HeerColors.white;
  static const Color mocha = HeerColors.darkMocha;
  static const Color golden = HeerColors.elegantGold;
  static const Color softBeige = HeerColors.softBeige;
}

class BookAppointmentScreen extends StatefulWidget {
  final String? serviceId;
  final String? serviceName;
  final int? price;
  final int? durationMinutes;
  final String? image;
  final String? categoryId;
  final String? serviceCategory;
  final String? serviceSubcategory;
  final String? staffId;
  final AppointmentModel? existingAppointment;

  const BookAppointmentScreen({
    super.key,
    this.serviceId,
    this.serviceName,
    this.price,
    this.durationMinutes,
    this.image,
    this.categoryId,
    this.serviceCategory,
    this.serviceSubcategory,
    this.staffId,
    this.existingAppointment,
  });

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _phoneController = TextEditingController();

  String? _selectedCategoryId;
  String? _selectedSubcategoryId;
  String? _selectedServiceId;
  String? _selectedStaffId;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isSaving = false;
  bool _initialized = false;

  bool get _isEditing => widget.existingAppointment != null;

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  Future<void> _prefill() async {
    final existing = widget.existingAppointment;
    if (existing != null) {
      _selectedServiceId = existing.serviceId.isNotEmpty ? existing.serviceId : null;
      _selectedStaffId = existing.staffId.isNotEmpty ? existing.staffId : null;
      _descriptionController.text = existing.description;
      _phoneController.text = existing.customerPhone;
      _selectedDate = existing.appointmentDate;
      _selectedTime = HeerFormatters.parseTime(existing.appointmentTime);
    } else {
      _selectedCategoryId = widget.categoryId?.isNotEmpty == true ? widget.categoryId : null;
      _selectedServiceId = widget.serviceId?.isNotEmpty == true ? widget.serviceId : null;
      _selectedStaffId = widget.staffId?.isNotEmpty == true ? widget.staffId : null;
      final uid = AuthService.instance.uid;
      if (uid.isNotEmpty) {
        final profile = await AuthService.instance.getCurrentUserProfile();
        if (mounted && _phoneController.text.isEmpty) {
          _phoneController.text = (profile?['phone'] as String?) ?? '';
        }
      }
    }
    if (mounted) setState(() => _initialized = true);
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(SalonSettings settings) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final maxDays = settings.advanceBookingDays > 0
        ? settings.advanceBookingDays
        : 60;
    final initial = _selectedDate != null && !_selectedDate!.isBefore(today)
        ? _selectedDate!
        : today.add(const Duration(days: 1));

    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: today.add(Duration(days: maxDays)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: SalonColors.blushPink,
              onPrimary: SalonColors.white,
              onSurface: SalonColors.mocha,
            ),
          ),
          child: child!,
        );
      },
    );
    if (date == null) return;
    if (!settings.isOpenOn(date)) {
      _showSnack(
        'The salon is closed on the selected date. Please pick another day.',
        isError: true,
      );
      return;
    }
    setState(() => _selectedDate = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 12, minute: 0),
    );
    if (time != null) setState(() => _selectedTime = time);
  }

  bool _validateDateTime() {
    if (_selectedDate == null || _selectedTime == null) {
      _showSnack('Please select appointment date and time.', isError: true);
      return false;
    }
    final scheduled = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );
    if (scheduled.isBefore(DateTime.now())) {
      _showSnack(
        'Appointment date and time cannot be in the past.',
        isError: true,
      );
      return false;
    }
    return true;
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red.shade700 : SalonColors.mocha,
        ),
      );
  }

  Future<void> _saveAppointment({
    required ServiceItemModel? service,
    required StaffMemberModel? staff,
    required List<StaffMemberModel> eligibleStaff,
  }) async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;
    if (!_validateDateTime()) return;

    if (service == null && !_isEditing) {
      _showSnack('Please select a service.', isError: true);
      return;
    }
    if (eligibleStaff.isEmpty || staff == null) {
      _showSnack(
        'No beauticians are currently available for this service.',
        isError: true,
      );
      return;
    }
    if (!staff.active || !staff.onDuty) {
      _showSnack(
        'Selected beautician is inactive or unavailable.',
        isError: true,
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    final user = AuthService.instance.currentUser;
    if (user == null) {
      setState(() => _isSaving = false);
      _showSnack('Please log in to continue.', isError: true);
      return;
    }

    final formattedTime = _selectedTime!.format(context);

    if (_isEditing) {
      final ex = widget.existingAppointment!;
      final updated = ex.copyWith(
        serviceId: service?.id ?? ex.serviceId,
        serviceName: service?.name ?? ex.serviceName,
        serviceCategory: service?.categoryName ?? ex.serviceCategory,
        serviceSubcategory: service?.subcategoryName ?? ex.serviceSubcategory,
        durationMinutes: service?.durationMinutes ?? ex.durationMinutes,
        price: (service?.price ?? ex.price).toDouble(),
        appointmentDate: _selectedDate!,
        appointmentTime: formattedTime,
        customerPhone: _phoneController.text.trim(),
        description: _descriptionController.text.trim(),
        staffId: staff.id,
        staffUid: staff.uid,
        staffName: staff.name,
        image: service?.imageUrl ?? ex.image,
      );
      final result =
          await AppointmentRepository.instance.updateAppointment(updated);
      if (!mounted) return;
      setState(() => _isSaving = false);
      if (result.success) {
        _showSnack('Appointment updated successfully.');
        Navigator.pop(context, true);
      } else {
        _showSnack(result.errorMessage ?? 'Update failed.', isError: true);
      }
      return;
    }

    final customer =
        await CustomerRepository.instance.streamCustomer(user.uid).first;
    final newAppointment = AppointmentModel(
      id: '',
      userId: user.uid,
      customerName: customer?.fullName ?? AuthService.instance.displayName,
      customerEmail: customer?.email ?? AuthService.instance.email,
      customerPhone: _phoneController.text.trim(),
      serviceId: service!.id,
      serviceName: service.name,
      serviceCategory: service.categoryName,
      serviceSubcategory: service.subcategoryName,
      durationMinutes: service.durationMinutes,
      price: service.price.toDouble(),
      appointmentDate: _selectedDate!,
      appointmentTime: formattedTime,
      appointmentStatus: AppointmentStatus.pending,
      paymentStatus: PaymentStatus.pending,
      paymentMethod: 'Cash at Salon',
      isConfirmed: false,
      staffId: staff.id,
      staffUid: staff.uid,
      staffName: staff.name,
      description: _descriptionController.text.trim(),
      image: service.imageUrl,
    );

    final result =
        await AppointmentRepository.instance.createAppointment(newAppointment);
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (result.success) {
      _showSnack('Appointment booked successfully!');
      Navigator.pop(context, true);
    } else {
      _showSnack(result.errorMessage ?? 'Booking failed.', isError: true);
    }
  }

  void _continueToPayment({
    required ServiceItemModel? service,
    required StaffMemberModel? staff,
    required List<StaffMemberModel> eligibleStaff,
  }) {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;
    if (!_validateDateTime()) return;
    if (service == null) {
      _showSnack('Please select a service.', isError: true);
      return;
    }
    if (eligibleStaff.isEmpty || staff == null) {
      _showSnack(
        'No beauticians are currently available for this service.',
        isError: true,
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(
          serviceId: service.id,
          serviceName: service.name,
          serviceCategory: service.categoryName,
          serviceSubcategory: service.subcategoryName,
          durationMinutes: service.durationMinutes,
          appointmentDate: _selectedDate!,
          appointmentTime: _selectedTime!,
          amount: service.price,
          image: service.imageUrl,
          description: _descriptionController.text.trim(),
          customerPhone: _phoneController.text.trim(),
          staffId: staff.id,
          staffUid: staff.uid,
          staffName: staff.name,
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: SalonColors.golden),
      filled: true,
      fillColor: SalonColors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: SalonColors.softBeige),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: SalonColors.softBeige),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: SalonColors.blushPink, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SalonColors.cream,
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Appointment' : 'Book Appointment',
          style: const TextStyle(
            color: SalonColors.mocha,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: SalonColors.cream,
        elevation: 0,
        iconTheme: const IconThemeData(color: SalonColors.mocha),
      ),
      body: !_initialized
          ? const Center(
              child: CircularProgressIndicator(color: SalonColors.blushPink),
            )
          : StreamBuilder<SalonSettings>(
              stream: SalonSettingsRepository.instance.streamSettings(),
              builder: (context, settingsSnap) {
                final settings = settingsSnap.data ?? const SalonSettings();
                if (!settings.onlineBookingEnabled && !_isEditing) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.event_busy,
                            size: 60,
                            color: SalonColors.blushPink,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Online Booking Paused',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: SalonColors.mocha,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Online appointment booking is currently disabled by ${settings.salonName}. Please check back soon or contact the salon.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: SalonColors.mocha),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return StreamBuilder<List<ServiceCategoryModel>>(
                  stream: CategoryRepository.instance
                      .streamCategories(activeOnly: true),
                  builder: (context, catSnap) =>
                      StreamBuilder<List<ServiceSubcategoryModel>>(
                    stream: CategoryRepository.instance
                        .streamSubcategories(activeOnly: true),
                    builder: (context, subSnap) =>
                        StreamBuilder<List<ServiceItemModel>>(
                      stream: ServiceRepository.instance
                          .streamServices(activeOnly: true),
                      builder: (context, svcSnap) =>
                          StreamBuilder<List<StaffMemberModel>>(
                        stream: StaffRepository.instance
                            .streamStaff(activeOnly: true),
                        builder: (context, staffSnap) {
                          if (svcSnap.connectionState ==
                                  ConnectionState.waiting &&
                              !svcSnap.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: SalonColors.blushPink,
                              ),
                            );
                          }

                          final categories = catSnap.data ?? const [];
                          final subcategories = subSnap.data ?? const [];
                          final services = (svcSnap.data ?? const [])
                              .where((s) => s.available)
                              .toList();
                          final allActiveStaff = (staffSnap.data ?? const [])
                              .where((s) => s.active && s.onDuty)
                              .toList();

                          if (services.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.spa_outlined,
                                      size: 56,
                                      color: SalonColors.blushPink,
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'No services added yet.',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: SalonColors.mocha,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Services will appear here once the salon Owner adds them.',
                                      textAlign: TextAlign.center,
                                      style:
                                          TextStyle(color: SalonColors.mocha),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          // Resolve initial category/service selection safely
                          if (_selectedServiceId != null &&
                              services
                                  .any((s) => s.id == _selectedServiceId)) {
                            final pre = services.firstWhere(
                              (s) => s.id == _selectedServiceId,
                            );
                            _selectedCategoryId ??= pre.categoryId;
                            _selectedSubcategoryId ??= pre.subcategoryId;
                          } else if (widget.serviceName != null &&
                              services.any(
                                (s) => s.name == widget.serviceName,
                              )) {
                            final pre = services.firstWhere(
                              (s) => s.name == widget.serviceName,
                            );
                            _selectedServiceId = pre.id;
                            _selectedCategoryId = pre.categoryId;
                            _selectedSubcategoryId = pre.subcategoryId;
                          }

                          if (_selectedCategoryId == null ||
                              !categories.any(
                                (c) => c.id == _selectedCategoryId,
                              )) {
                            _selectedCategoryId = categories.isNotEmpty
                                ? categories.first.id
                                : services.first.categoryId;
                          }

                          final catSubs = subcategories
                              .where(
                                (s) => s.categoryId == _selectedCategoryId,
                              )
                              .toList();
                          if (_selectedSubcategoryId == null ||
                              !catSubs.any(
                                (s) => s.id == _selectedSubcategoryId,
                              )) {
                            _selectedSubcategoryId =
                                catSubs.isNotEmpty ? catSubs.first.id : null;
                          }

                          final filteredServices = services.where((s) {
                            if (_selectedCategoryId != null &&
                                s.categoryId != _selectedCategoryId) {
                              return false;
                            }
                            if (_selectedSubcategoryId != null &&
                                s.subcategoryId != _selectedSubcategoryId) {
                              return false;
                            }
                            return true;
                          }).toList();

                          final effectiveServices = filteredServices.isNotEmpty
                              ? filteredServices
                              : services
                                  .where(
                                    (s) => s.categoryId == _selectedCategoryId,
                                  )
                                  .toList();

                          if (_selectedServiceId == null ||
                              !effectiveServices.any(
                                (s) => s.id == _selectedServiceId,
                              )) {
                            _selectedServiceId = effectiveServices.isNotEmpty
                                ? effectiveServices.first.id
                                : null;
                          }

                          final currentService = _selectedServiceId == null
                              ? null
                              : effectiveServices
                                  .where((s) => s.id == _selectedServiceId)
                                  .firstOrNull;

                          // Filter real registered staff eligible for the selected service & day
                          final eligibleStaff = allActiveStaff.where((st) {
                            if (currentService != null &&
                                !st.canPerformService(
                                  serviceId: currentService.id,
                                  categoryId: currentService.categoryId,
                                )) {
                              return false;
                            }
                            if (_selectedDate != null &&
                                !st.worksOnDate(_selectedDate!)) {
                              return false;
                            }
                            return true;
                          }).toList();

                          if (_selectedStaffId == null ||
                              !eligibleStaff.any(
                                (s) => s.id == _selectedStaffId,
                              )) {
                            _selectedStaffId = eligibleStaff.isNotEmpty
                                ? eligibleStaff.first.id
                                : null;
                          }

                          final currentStaff = _selectedStaffId == null
                              ? null
                              : eligibleStaff
                                  .where((s) => s.id == _selectedStaffId)
                                  .firstOrNull;

                          return SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(15),
                                    child: HeerImage(
                                      currentService?.imageUrl ??
                                          'assets/images/salon_lounge.jpg',
                                      height: 180,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    _isEditing
                                        ? 'Update Your Appointment'
                                        : 'Book Your Beauty Session',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: SalonColors.mocha,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Open ${settings.openingTime} – ${settings.closingTime}',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      color: SalonColors.golden,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 18),

                                  // Main Category
                                  if (categories.isNotEmpty) ...[
                                    const Text(
                                      'Main Category',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: SalonColors.mocha,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    DropdownButtonFormField<String>(
                                      initialValue: _selectedCategoryId,
                                      decoration: _fieldDecoration(
                                        hint: 'Select category',
                                        icon: Icons.category_outlined,
                                      ),
                                      items: categories
                                          .map(
                                            (c) => DropdownMenuItem(
                                              value: c.id,
                                              child: Text(
                                                c.name,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: _isSaving
                                          ? null
                                          : (v) {
                                              if (v == null) return;
                                              setState(() {
                                                _selectedCategoryId = v;
                                                _selectedSubcategoryId = null;
                                                _selectedServiceId = null;
                                              });
                                            },
                                    ),
                                    const SizedBox(height: 14),
                                  ],

                                  // Subcategory
                                  if (catSubs.isNotEmpty) ...[
                                    const Text(
                                      'Subcategory',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: SalonColors.mocha,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    DropdownButtonFormField<String>(
                                      initialValue: _selectedSubcategoryId,
                                      decoration: _fieldDecoration(
                                        hint: 'Select subcategory',
                                        icon: Icons.subdirectory_arrow_right,
                                      ),
                                      items: catSubs
                                          .map(
                                            (s) => DropdownMenuItem(
                                              value: s.id,
                                              child: Text(
                                                s.name,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: _isSaving
                                          ? null
                                          : (v) {
                                              if (v == null) return;
                                              setState(() {
                                                _selectedSubcategoryId = v;
                                                _selectedServiceId = null;
                                              });
                                            },
                                    ),
                                    const SizedBox(height: 14),
                                  ],

                                  // Individual Service
                                  const Text(
                                    'Select Service',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: SalonColors.mocha,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  if (effectiveServices.isEmpty)
                                    const Padding(
                                      padding: EdgeInsets.only(bottom: 12),
                                      child: Text(
                                        'No available services in this category.',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    )
                                  else
                                    DropdownButtonFormField<String>(
                                      initialValue: _selectedServiceId,
                                      decoration: _fieldDecoration(
                                        hint: 'Choose a service',
                                        icon: Icons.spa_outlined,
                                      ),
                                      items: effectiveServices
                                          .map(
                                            (s) => DropdownMenuItem(
                                              value: s.id,
                                              child: Text(
                                                '${s.name} (${HeerFormatters.formatPrice(s.price)})',
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: _isSaving
                                          ? null
                                          : (v) => setState(
                                                () => _selectedServiceId = v,
                                              ),
                                      validator: (v) => v == null || v.isEmpty
                                          ? 'Please select a service'
                                          : null,
                                    ),
                                  if (currentService != null) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: SalonColors.softBeige
                                            .withValues(alpha: 0.45),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Duration: ${HeerFormatters.durationText(currentService.durationMinutes)}',
                                            style: const TextStyle(
                                              color: SalonColors.mocha,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            HeerFormatters.formatPrice(
                                              currentService.price,
                                            ),
                                            style: const TextStyle(
                                              color: SalonColors.mocha,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 16),

                                  // Date & Time Pickers
                                  const Text(
                                    'Date & Time',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: SalonColors.mocha,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: InkWell(
                                          onTap: _isSaving
                                              ? null
                                              : () => _pickDate(settings),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 15,
                                            ),
                                            decoration: BoxDecoration(
                                              color: SalonColors.white,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: SalonColors.softBeige,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.calendar_today_outlined,
                                                  size: 18,
                                                  color: SalonColors.golden,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    _selectedDate == null
                                                        ? 'Select Date'
                                                        : HeerFormatters
                                                            .shortDate(
                                                            _selectedDate!,
                                                          ),
                                                    style: const TextStyle(
                                                      color: SalonColors.mocha,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: InkWell(
                                          onTap: _isSaving ? null : _pickTime,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 15,
                                            ),
                                            decoration: BoxDecoration(
                                              color: SalonColors.white,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: SalonColors.softBeige,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.access_time,
                                                  size: 18,
                                                  color: SalonColors.golden,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    _selectedTime == null
                                                        ? 'Select Time'
                                                        : _selectedTime!
                                                            .format(context),
                                                    style: const TextStyle(
                                                      color: SalonColors.mocha,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),

                                  // Real Firebase Beautician Selection (strictly no dummy staff)
                                  const Text(
                                    'Select Beautician',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: SalonColors.mocha,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  if (eligibleStaff.isEmpty)
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: SalonColors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: Colors.orange.shade200,
                                        ),
                                      ),
                                      child: const Row(
                                        children: [
                                          Icon(
                                            Icons.info_outline,
                                            color: HeerColors.warning,
                                          ),
                                          SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              'No beauticians are currently available for this service.',
                                              style: TextStyle(
                                                color: SalonColors.mocha,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    DropdownButtonFormField<String>(
                                      initialValue: _selectedStaffId,
                                      decoration: _fieldDecoration(
                                        hint: 'Choose a beautician',
                                        icon: Icons.badge_outlined,
                                      ),
                                      items: eligibleStaff
                                          .map(
                                            (st) => DropdownMenuItem(
                                              value: st.id,
                                              child: Text(
                                                '${st.name} • ${st.specialization}',
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: _isSaving
                                          ? null
                                          : (v) => setState(
                                                () => _selectedStaffId = v,
                                              ),
                                      validator: (v) => v == null || v.isEmpty
                                          ? 'Please select a beautician'
                                          : null,
                                    ),
                                  const SizedBox(height: 16),

                                  // Contact Phone
                                  const Text(
                                    'Contact Phone',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: SalonColors.mocha,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _phoneController,
                                    keyboardType: TextInputType.phone,
                                    enabled: !_isSaving,
                                    decoration: _fieldDecoration(
                                      hint: 'e.g. 0300-1234567',
                                      icon: Icons.phone_outlined,
                                    ),
                                    validator: (v) {
                                      if (v == null || v.trim().isEmpty) {
                                        return 'Please enter your phone number';
                                      }
                                      if (v.trim().length < 7 ||
                                          v.trim().length > 16) {
                                        return 'Enter a valid phone number (7-16 digits)';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 16),

                                  // Notes
                                  const Text(
                                    'Appointment Notes / Preferences',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: SalonColors.mocha,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _descriptionController,
                                    maxLines: 3,
                                    maxLength: 250,
                                    enabled: !_isSaving,
                                    decoration: _fieldDecoration(
                                      hint:
                                          'Describe your style preferences or special requests...',
                                      icon: Icons.notes_outlined,
                                    ),
                                    validator: (v) {
                                      final text = v?.trim() ?? '';
                                      if (text.isEmpty) {
                                        return 'Please enter appointment notes or preferences';
                                      }
                                      if (text.length < 5) {
                                        return 'Notes must be at least 5 characters';
                                      }
                                      return null;
                                    },
                                  ),
                                  if (settings.bookingPolicyNotes.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      'Policy: ${settings.bookingPolicyNotes}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: SalonColors.mocha
                                            .withValues(alpha: 0.7),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 22),

                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: (_isSaving ||
                                              eligibleStaff.isEmpty ||
                                              currentService == null)
                                          ? null
                                          : () => _saveAppointment(
                                                service: currentService,
                                                staff: currentStaff,
                                                eligibleStaff: eligibleStaff,
                                              ),
                                      style: HeerButtons.primary(
                                        height: 52,
                                        radius: 14,
                                      ),
                                      icon: _isSaving
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : Icon(
                                              _isEditing
                                                  ? Icons.save_outlined
                                                  : Icons.check_circle_outline,
                                            ),
                                      label: Text(
                                        _isSaving
                                            ? 'SAVING...'
                                            : (_isEditing
                                                ? 'UPDATE APPOINTMENT'
                                                : 'BOOK APPOINTMENT (PAY AT SALON)'),
                                      ),
                                    ),
                                  ),
                                  if (!_isEditing) ...[
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: (_isSaving ||
                                                eligibleStaff.isEmpty ||
                                                currentService == null)
                                            ? null
                                            : () => _continueToPayment(
                                                  service: currentService,
                                                  staff: currentStaff,
                                                  eligibleStaff: eligibleStaff,
                                                ),
                                        style: HeerButtons.secondary(
                                          height: 50,
                                          radius: 14,
                                        ),
                                        icon: const Icon(Icons.payment_outlined),
                                        label: const Text(
                                          'PROCEED TO PAYMENT OPTIONS',
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
