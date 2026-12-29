import 'package:flutter/material.dart';

import '../../customer/authentication/logout_helper.dart';
import '../../customer/authentication/welcome_screen.dart';
import '../../services/auth_service.dart';
import '../../theme/heer_theme.dart';
import '../admin_theme.dart';
import 'dashboard.dart';

/// Logs the Owner/Admin/Staff out of Firebase Auth and returns to StaffLoginScreen.
Future<void> adminLogout(BuildContext context) async {
  await AuthService.instance.logout();
  if (!context.mounted) return;
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const StaffLoginScreen()),
    (route) => false,
  );
}

/// Reuses the exact Customer Panel logout confirmation dialog, ends the
/// Firebase Auth session, and returns to the Welcome screen (clearing the stack).
Future<void> confirmAdminLogout(
  BuildContext context, {
  bool toWelcome = true,
}) =>
    confirmLogout(context);

class StaffLoginScreen extends StatefulWidget {
  const StaffLoginScreen({super.key});

  @override
  State<StaffLoginScreen> createState() => _StaffLoginScreenState();
}

class _StaffLoginScreenState extends State<StaffLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;
  bool _adminOrOwnerOnly = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    final result = _adminOrOwnerOnly
        ? await AuthService.instance.adminLogin(
            email: _email.text,
            password: _password.text,
          )
        : await AuthService.instance.staffLogin(
            email: _email.text,
            password: _password.text,
          );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!result.success) {
      AdminUi.snack(
        context,
        result.errorMessage ?? 'Login failed',
        isError: true,
      );
      return;
    }

    final role = result.role ?? UserRoles.staff;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => AdminDashboard(userRole: role)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.cream,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 140,
                        height: 140,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AdminColors.golden,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AdminColors.mocha.withValues(alpha: 0.08),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Management & Staff Portal',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: AdminColors.mocha,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Sign in with your Owner, Admin / Manager, or Staff account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: AdminColors.mocha.withValues(alpha: 0.75),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment<bool>(
                          value: false,
                          label: Text('All Staff Roles'),
                        ),
                        ButtonSegment<bool>(
                          value: true,
                          label: Text('Owner / Admin'),
                        ),
                      ],
                      selected: {_adminOrOwnerOnly},
                      onSelectionChanged: _isLoading
                          ? null
                          : (selection) {
                              setState(
                                () => _adminOrOwnerOnly = selection.first,
                              );
                            },
                    ),
                    const SizedBox(height: 20),
                    AdminUi.field(
                      _email,
                      'Email address',
                      keyboardType: TextInputType.emailAddress,
                      validator: AdminUi.validateEmail,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextFormField(
                        controller: _password,
                        obscureText: _obscure,
                        enabled: !_isLoading,
                        onFieldSubmitted: (_) => _isLoading ? null : _login(),
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Please enter your password'
                            : null,
                        decoration: AdminUi.inputDecoration(
                          'Password',
                        ).copyWith(
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: AdminColors.golden,
                            ),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: HeerButtons.primary(height: 52, radius: 14),
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('LOGIN'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: _isLoading
                          ? null
                          : () {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (_) => const WelcomeScreen(),
                                ),
                                (route) => false,
                              );
                            },
                      style: HeerButtons.outlined(height: 48, radius: 14),
                      child: const Text('Back to Customer Portal'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
