import 'package:flutter/material.dart';

import '../../theme/heer_theme.dart';

/// Colors and small reusable widgets shared by all authentication screens.
class AuthColors {
  static const Color cream = HeerColors.warmCream;
  static const Color blushPink = HeerColors.dustyRose;
  static const Color mocha = HeerColors.darkMocha;
  static const Color mutedBrown = HeerColors.mutedBrown;
  static const Color golden = HeerColors.elegantGold;
  static const Color softBeige = HeerColors.softBeige;
  static const Color softRoseBorder = HeerColors.softRoseBorder;
  static const Color error = HeerColors.destructive;
}

InputDecoration authInputDecoration({
  required String hint,
  IconData? icon,
  Widget? suffix,
}) {
  OutlineInputBorder border(Color color, [double width = 1.2]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AuthColors.mutedBrown),
    prefixIcon: icon == null ? null : Icon(icon, color: AuthColors.golden),
    suffixIcon: suffix,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: border(AuthColors.softRoseBorder),
    enabledBorder: border(AuthColors.softRoseBorder),
    focusedBorder: border(AuthColors.blushPink, 1.8),
    errorBorder: border(AuthColors.error),
    focusedErrorBorder: border(AuthColors.error, 1.8),
  );
}

/// Small bold label shown above a text field.
class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: AuthColors.mocha,
          fontSize: 14,
        ),
      ),
    );
  }
}

/// Primary button. While [isLoading] it is disabled and shows a spinner.
class AuthButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  const AuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: HeerButtons.primary(height: 54, radius: 14),
        child: isLoading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
      ),
    );
  }
}

void showAuthSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AuthColors.error : AuthColors.mocha,
        behavior: SnackBarBehavior.floating,
      ),
    );
}
