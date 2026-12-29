import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../theme/heer_theme.dart';

class AccountSecurityScreen extends StatefulWidget {
  const AccountSecurityScreen({super.key});

  @override
  State<AccountSecurityScreen> createState() => _AccountSecurityScreenState();
}

class _AccountSecurityScreenState extends State<AccountSecurityScreen> {
  final _formKey = GlobalKey<FormState>();
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool hideCurrentPassword = true;
  bool hideNewPassword = true;
  bool hideConfirmPassword = true;
  bool isSaving = false;

  final Color cream = HeerColors.warmCream;
  final Color blushPink = HeerColors.dustyRose;
  final Color mocha = HeerColors.darkMocha;

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Widget passwordField({
    required String label,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: mocha),
        filled: true,
        fillColor: Colors.white,
        suffixIcon: IconButton(
          icon: Icon(
            obscureText ? Icons.visibility_off : Icons.visibility,
            color: mocha,
          ),
          onPressed: onToggle,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: blushPink, width: 2),
        ),
      ),
    );
  }

  Future<void> savePassword() async {
    if (!_formKey.currentState!.validate() || isSaving) return;
    setState(() => isSaving = true);
    final res = await AuthService.instance.changePassword(
      currentPassword: currentPasswordController.text,
      newPassword: newPasswordController.text,
    );
    if (!mounted) return;
    setState(() => isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          res.success
              ? 'Password updated successfully!'
              : (res.errorMessage ?? 'Could not update password.'),
        ),
        backgroundColor: res.success ? mocha : Colors.red.shade700,
      ),
    );
    if (res.success) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text('Account Security'),
        backgroundColor: cream,
        foregroundColor: mocha,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Icon(Icons.lock_outline, size: 65, color: mocha),
              ),
              const SizedBox(height: 15),
              Center(
                child: Text(
                  'Keep Your Account Secure',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: mocha,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Update your password to protect your account.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: mocha),
                ),
              ),
              const SizedBox(height: 30),
              Text(
                'Change Password',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: mocha,
                ),
              ),
              const SizedBox(height: 18),
              passwordField(
                label: 'Current Password',
                controller: currentPasswordController,
                obscureText: hideCurrentPassword,
                onToggle: () => setState(
                  () => hideCurrentPassword = !hideCurrentPassword,
                ),
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Please enter current password'
                    : null,
              ),
              const SizedBox(height: 18),
              passwordField(
                label: 'New Password',
                controller: newPasswordController,
                obscureText: hideNewPassword,
                onToggle: () =>
                    setState(() => hideNewPassword = !hideNewPassword),
                validator: (value) => (value == null || value.length < 6)
                    ? 'Password must be at least 6 characters'
                    : null,
              ),
              const SizedBox(height: 18),
              passwordField(
                label: 'Confirm New Password',
                controller: confirmPasswordController,
                obscureText: hideConfirmPassword,
                onToggle: () => setState(
                  () => hideConfirmPassword = !hideConfirmPassword,
                ),
                validator: (value) => value != newPasswordController.text
                    ? 'Passwords do not match'
                    : null,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isSaving ? null : savePassword,
                  style: HeerButtons.primary(height: 50, radius: 12),
                  child: Text(isSaving ? 'Updating...' : 'Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
