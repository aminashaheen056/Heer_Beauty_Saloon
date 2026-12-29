import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../admin_theme.dart';
import 'staff_login.dart';

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  String _role = UserRoles.staff;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await AuthService.instance.getCurrentUserProfile();
    if (!mounted) return;
    setState(() {
      _name.text = (data?['fullName'] as String?) ??
          AuthService.instance.displayName;
      _email.text =
          (data?['email'] as String?) ?? AuthService.instance.email;
      _phone.text = (data?['phone'] as String?) ?? '';
      _address.text = (data?['address'] as String?) ?? '';
      _role = AuthService.instance.normalizeRole(data?['role'] as String?);
      _loading = false;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final res = await AuthService.instance.updateOwnProfile(
      fullName: _name.text,
      phone: _phone.text,
      address: _address.text,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    AdminUi.snack(
      context,
      res.success
          ? 'Profile updated in Firestore'
          : (res.errorMessage ?? 'Update failed'),
      isError: !res.success,
    );
  }

  Future<void> _changePassword() async {
    final ok = await AdminUi.changePasswordDialog(context);
    if (ok && mounted) AdminUi.snack(context, 'Password changed successfully');
  }

  Future<void> _logout() async {
    final ok = await AdminUi.confirm(
      context,
      title: 'Logout',
      message: 'Are you sure you want to log out?',
      confirmText: 'Logout',
      danger: true,
    );
    if (ok && mounted) adminLogout(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar('My Profile'),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AdminColors.blushPink),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 110,
                        height: 110,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AdminColors.golden,
                            width: 2,
                          ),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _name.text,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AdminColors.mocha,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(child: AdminUi.statusChip(UserRoles.label(_role))),
                    const SizedBox(height: 24),
                    AdminUi.sectionTitle('Personal Information'),
                    AdminUi.field(
                      _name,
                      'Full name',
                      validator: AdminUi.validateRequired,
                    ),
                    AdminUi.field(
                      _email,
                      'Email address',
                      readOnly: true,
                    ),
                    AdminUi.field(
                      _phone,
                      'Phone number',
                      keyboardType: TextInputType.phone,
                    ),
                    AdminUi.field(
                      _address,
                      'Address',
                    ),
                    const SizedBox(height: 4),
                    AdminUi.primaryButton(
                      _saving ? 'SAVING...' : 'SAVE CHANGES',
                      _saving ? null : _save,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 50,
                      child: OutlinedButton(
                        onPressed: _changePassword,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AdminColors.mocha,
                          side: const BorderSide(color: AdminColors.golden),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Change Password'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 50,
                      child: OutlinedButton(
                        onPressed: _logout,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AdminColors.red,
                          side: const BorderSide(color: AdminColors.red),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Logout'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
