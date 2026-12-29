import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/validators.dart';
import '../widgets/customer_nav_shell.dart';
import 'auth_ui.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    final result = await AuthService.instance.signUp(
      name: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.success) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const CustomerNavShell()),
            (route) => false,
      );
    } else {
      showAuthSnackBar(context, result.errorMessage!, isError: true);
    }
  }

  Widget _visibilityToggle(bool obscured, VoidCallback onTap) {
    return IconButton(
      icon: Icon(
        obscured ? Icons.visibility_off : Icons.visibility,
        color: AuthColors.golden,
      ),
      onPressed: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: AuthColors.mocha,
                      size: 27,
                    ),
                  ),
                ),
                const Center(
                  child: Image(
                    image: AssetImage('assets/images/logo.png'),
                    width: 200,
                    height: 200,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: AuthColors.mocha,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Join HEER Beauty Salon and experience beauty.',
                  style: TextStyle(fontSize: 13, color: AuthColors.mocha),
                ),
                const SizedBox(height: 25),

                const FieldLabel('Full Name'),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  enabled: !_isLoading,
                  decoration: authInputDecoration(
                    hint: 'Enter your full name',
                  ),
                  validator: (v) => Validators.required(v, 'full name'),
                ),
                const SizedBox(height: 18),

                const FieldLabel('Email Address'),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  enabled: !_isLoading,
                  decoration: authInputDecoration(
                    hint: 'Enter your email',
                  ),
                  validator: Validators.email,
                ),
                const SizedBox(height: 18),

                const FieldLabel('Password'),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.next,
                  enabled: !_isLoading,
                  decoration: authInputDecoration(
                    hint: 'At least 6 characters',
                    suffix: _visibilityToggle(
                      _obscurePassword,
                          () => setState(
                              () => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: Validators.newPassword,
                ),
                const SizedBox(height: 18),

                const FieldLabel('Confirm Password'),
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  textInputAction: TextInputAction.done,
                  enabled: !_isLoading,
                  onFieldSubmitted: (_) => _isLoading ? null : _signUp(),
                  decoration: authInputDecoration(
                    hint: 'Re-enter your password',
                    suffix: _visibilityToggle(
                      _obscureConfirmPassword,
                          () => setState(() =>
                      _obscureConfirmPassword = !_obscureConfirmPassword),
                    ),
                  ),
                  validator: (v) => Validators.confirmPassword(
                      v, _passwordController.text),
                ),
                const SizedBox(height: 30),

                AuthButton(
                  label: 'CREATE ACCOUNT',
                  isLoading: _isLoading,
                  onPressed: _signUp,
                ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Already have an account?',
                      style: TextStyle(color: AuthColors.mocha),
                    ),
                    TextButton(
                      onPressed:
                      _isLoading ? null : () => Navigator.pop(context),
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          color: AuthColors.blushPink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
