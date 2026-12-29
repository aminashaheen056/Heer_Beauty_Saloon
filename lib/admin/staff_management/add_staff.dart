import 'package:flutter/material.dart';

import '../../models/service_models.dart';
import '../../models/staff_model.dart';
import '../../services/auth_service.dart';
import '../../services/category_repository.dart';
import '../../services/staff_repository.dart';
import '../../theme/heer_theme.dart';
import '../admin_theme.dart';

/// Adds a new staff member to Firestore (optionally provisioning their Firebase Auth login),
/// or edits an existing [StaffMemberModel]. Only Owner, Admin/Manager, and Staff/Beautician roles exist.
class AddStaffScreen extends StatefulWidget {
  final StaffMemberModel? staff;

  const AddStaffScreen({super.key, this.staff});

  @override
  State<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends State<AddStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _specialization;
  late final TextEditingController _experience;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _description;
  final TextEditingController _loginPassword = TextEditingController();

  late String _role;
  late String _image;
  late Set<String> _eligibleCategoryIds;
  bool _createLoginAccount = false;
  bool _saving = false;
  bool _isCurrentUserOwner = false;

  bool get _editing => widget.staff != null;

  @override
  void initState() {
    super.initState();
    final s = widget.staff;
    _name = TextEditingController(text: s?.name ?? '');
    _specialization = TextEditingController(text: s?.specialization ?? '');
    _experience = TextEditingController(text: s?.experience ?? '');
    _phone = TextEditingController(text: s?.phone ?? '');
    _email = TextEditingController(text: s?.email ?? '');
    _description = TextEditingController(text: s?.description ?? '');
    _role = s?.role ?? UserRoles.staff;
    _image = s?.imageUrl ?? '';
    _eligibleCategoryIds = Set<String>.from(s?.eligibleCategoryIds ?? const []);
    _loadCurrentRole();
  }

  Future<void> _loadCurrentRole() async {
    final role = await AuthService.instance.getCurrentUserRole();
    if (!mounted) return;
    setState(() => _isCurrentUserOwner = UserRoles.isOwner(role));
  }

  @override
  void dispose() {
    _name.dispose();
    _specialization.dispose();
    _experience.dispose();
    _phone.dispose();
    _email.dispose();
    _description.dispose();
    _loginPassword.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    final s = widget.staff;
    final model = StaffMemberModel(
      id: s?.id ?? '',
      uid: s?.uid ?? '',
      name: _name.text.trim(),
      role: _role,
      specialization: _specialization.text.trim(),
      experience: _experience.text.trim(),
      rating: s?.rating ?? 0,
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      imageUrl: _image,
      description: _description.text.trim(),
      active: s?.active ?? true,
      onDuty: s?.onDuty ?? true,
      workingDays: s?.workingDays ??
          const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
      startTime: s?.startTime ?? '10:00 AM',
      endTime: s?.endTime ?? '08:00 PM',
      eligibleCategoryIds: _eligibleCategoryIds.toList(),
      eligibleServiceIds: s?.eligibleServiceIds ?? const [],
    );

    final res = await StaffRepository.instance.saveStaff(
      model,
      loginPassword: (!_editing && _createLoginAccount)
          ? _loginPassword.text.trim()
          : null,
    );

    if (!mounted) return;
    setState(() => _saving = false);

    if (!res.success) {
      AdminUi.snack(
        context,
        res.errorMessage ?? 'Could not save staff member',
        isError: true,
      );
      return;
    }

    AdminUi.snack(
      context,
      _editing ? 'Staff member updated' : 'Staff member added to Firestore',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar(_editing ? 'Edit Staff' : 'Add Staff'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ClipOval(
                  child: HeerImage(
                    _image,
                    width: 110,
                    height: 110,
                    fit: BoxFit.cover,
                    fallbackIcon: Icons.person,
                    fallbackIconSize: 48,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              AdminImagePicker(
                value: _image,
                storageFolder: 'staff',
                onChanged: (v) => setState(() => _image = v),
              ),
              AdminUi.field(
                _name,
                'Full name',
                icon: Icons.person_outline,
                validator: AdminUi.validateRequired,
              ),
              AdminUi.dropdown<String>(
                value: _role,
                items: (_isCurrentUserOwner || _role == UserRoles.owner)
                    ? const [
                        UserRoles.staff,
                        UserRoles.admin,
                        UserRoles.owner,
                      ]
                    : const [
                        UserRoles.staff,
                        UserRoles.admin,
                      ],
                label: 'Role',
                icon: Icons.verified_user_outlined,
                itemLabel: UserRoles.label,
                onChanged: (v) => setState(() => _role = v ?? _role),
              ),
              AdminUi.field(
                _specialization,
                'Specialization',
                icon: Icons.workspace_premium_outlined,
                hint: 'e.g. Hair Cutting & Styling',
                validator: AdminUi.validateRequired,
              ),
              AdminUi.field(
                _experience,
                'Experience',
                icon: Icons.timeline,
                hint: 'e.g. 5 years',
                validator: AdminUi.validateRequired,
              ),
              AdminUi.field(
                _phone,
                'Phone number',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: AdminUi.validateRequired,
              ),
              AdminUi.field(
                _email,
                'Email address',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: AdminUi.validateEmail,
              ),
              AdminUi.field(
                _description,
                'About',
                icon: Icons.notes,
                maxLines: 3,
                validator: AdminUi.validateRequired,
              ),
              StreamBuilder<List<ServiceCategoryModel>>(
                stream: CategoryRepository.instance.streamCategories(
                  activeOnly: true,
                ),
                builder: (context, snap) {
                  final cats = snap.data ?? const [];
                  if (cats.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      const Text(
                        'Eligible Service Categories (leave unselected for all)',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: AdminColors.mocha,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: cats.map((c) {
                          final selected = _eligibleCategoryIds.contains(c.id);
                          return FilterChip(
                            label: Text(c.name),
                            selected: selected,
                            showCheckmark: false,
                            selectedColor: AdminColors.blushPink,
                            labelStyle: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : AdminColors.mocha,
                            ),
                            onSelected: (v) => setState(() {
                              if (v) {
                                _eligibleCategoryIds.add(c.id);
                              } else {
                                _eligibleCategoryIds.remove(c.id);
                              }
                            }),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                    ],
                  );
                },
              ),
              if (!_editing) ...[
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Create App Login Account',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AdminColors.mocha,
                    ),
                  ),
                  subtitle: const Text(
                    'Provision Firebase Auth credentials for this staff member',
                    style: TextStyle(fontSize: 12),
                  ),
                  value: _createLoginAccount,
                  activeTrackColor: AdminColors.blushPink,
                  onChanged: (v) => setState(() => _createLoginAccount = v),
                ),
                if (_createLoginAccount)
                  AdminUi.field(
                    _loginPassword,
                    'Initial Login Password',
                    icon: Icons.lock_outline,
                    obscure: true,
                    validator: (v) => (v == null || v.length < 6)
                        ? 'Password must be at least 6 characters'
                        : null,
                  ),
              ],
              const SizedBox(height: 8),
              AdminUi.primaryButton(
                _saving
                    ? 'SAVING...'
                    : (_editing ? 'SAVE CHANGES' : 'ADD STAFF MEMBER'),
                _saving ? null : _save,
                icon: _editing ? Icons.save : Icons.person_add_alt_1,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
