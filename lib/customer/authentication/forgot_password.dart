import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/validators.dart';
import 'auth_ui.dart';

class ForgotPasswordScreen extends StatefulWidget {
  /// Pre-fills the email typed on the Login screen (if any).
  final String initialEmail;

  const ForgotPasswordScreen({super.key, this.initialEmail = ''});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;

  bool _isLoading = false;
  bool _emailSent = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    final result =
    await AuthService.instance.sendPasswordReset(_emailController.text);

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _emailSent = result.success;
    });

    if (result.success) {
      showAuthSnackBar(
        context,
        'Password reset email sent to ${_emailController.text.trim()}.',
      );
    } else {
      showAuthSnackBar(context, result.errorMessage!, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.cream,
      appBar: AppBar(
        backgroundColor: AuthColors.cream,
        elevation: 0,
        iconTheme: const IconThemeData(color: AuthColors.mocha),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Container(
                  height: 110,
                  width: 110,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AuthColors.softBeige, width: 2),
                  ),
                  child: Icon(
                    _emailSent ? Icons.mark_email_read_outlined : Icons.lock_reset,
                    size: 60,
                    color: AuthColors.golden,
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'Forgot Password?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: AuthColors.mocha,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  _emailSent
                      ? 'We have sent a password reset link to your email. '
                      'Open it to choose a new password, then log in. '
                      'Check your spam folder if you cannot find it.'
                      : 'No worries! Enter your registered email address '
                      'and we will send you a link to reset your password.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: AuthColors.mocha,
                  ),
                ),
                const SizedBox(height: 35),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: FieldLabel('Email Address'),
                ),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  enabled: !_isLoading,
                  onFieldSubmitted: (_) => _isLoading ? null : _sendResetLink(),
                  decoration: authInputDecoration(
                    hint: 'Enter your registered email',
                    icon: Icons.email_outlined,
                  ),
                  validator: Validators.email,
                ),
                const SizedBox(height: 30),
                AuthButton(
                  label: _emailSent ? 'RESEND LINK' : 'SEND RESET LINK',
                  isLoading: _isLoading,
                  onPressed: _sendResetLink,
                ),
                const SizedBox(height: 25),
                TextButton(
                  onPressed: _isLoading ? null : () => Navigator.pop(context),
                  child: const Text(
                    'Back to Login',
                    style: TextStyle(
                      color: AuthColors.mocha,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
