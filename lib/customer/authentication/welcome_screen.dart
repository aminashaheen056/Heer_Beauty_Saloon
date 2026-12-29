import 'package:flutter/material.dart';

import '../../theme/heer_theme.dart';
import 'login_screen.dart';
import 'sign_up_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _openLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _openSignUp(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SignUpScreen()),
    );
  }

  void _openStaffAccess(BuildContext context) {
    Navigator.pushNamed(context, '/staff-login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HeerColors.warmCream,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxHeight < 700;
            final logoSize = isCompact ? 116.0 : 156.0;
            final gapLarge = isCompact ? 20.0 : 28.0;
            final gapMedium = isCompact ? 14.0 : 22.0;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 32).clamp(0.0, double.infinity),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: isCompact ? 8 : 24),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // HEER Beauty Saloon Logo
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: HeerColors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: HeerColors.softBeige,
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: HeerColors.darkMocha
                                        .withValues(alpha: 0.06),
                                    blurRadius: 22,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/images/logo.png',
                                  height: logoSize,
                                  width: logoSize,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),

                            SizedBox(height: gapLarge),

                            // Brand Name
                            const Text(
                              'HEER BEAUTY SALOON',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: HeerColors.elegantGold,
                                letterSpacing: 2.6,
                              ),
                            ),

                            const SizedBox(height: 6),

                            // Tagline
                            const Text(
                              'Look Beautiful, Feel Confident.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontStyle: FontStyle.italic,
                                color: HeerColors.blushPink,
                                letterSpacing: 0.4,
                              ),
                            ),

                            SizedBox(height: gapMedium),

                            // Subtle Gold Divider
                            Container(
                              height: 1.5,
                              width: 64,
                              decoration: BoxDecoration(
                                color: HeerColors.elegantGold
                                    .withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),

                            SizedBox(height: gapMedium),

                            // Welcoming Heading
                            Text(
                              'Your Sanctuary of\nTimeless Beauty',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: isCompact ? 25 : 28,
                                fontWeight: FontWeight.w700,
                                color: HeerColors.darkMocha,
                                height: 1.25,
                                letterSpacing: 0.2,
                              ),
                            ),

                            const SizedBox(height: 10),

                            // Short Description
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                'Book bespoke hair, skin, makeup, and bridal services '
                                'tailored to your elegance.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  height: 1.55,
                                  color: HeerColors.mutedBrown,
                                ),
                              ),
                            ),

                            SizedBox(height: isCompact ? 24 : 34),

                            // Primary Login Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => _openLogin(context),
                                style:
                                    HeerButtons.primary(height: 52, radius: 14),
                                child: const Text('Login'),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Secondary Sign Up Button
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () => _openSignUp(context),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 52),
                                  backgroundColor: HeerColors.white,
                                  foregroundColor: HeerColors.darkMocha,
                                  side: const BorderSide(
                                    color: HeerColors.softBeige,
                                    width: 1.5,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                child: const Text('Sign Up'),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          // Discreet Staff / Admin Access Link
                          child: TextButton(
                            onPressed: () => _openStaffAccess(context),
                            style: TextButton.styleFrom(
                              foregroundColor: HeerColors.mutedBrown,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              textStyle: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.3,
                              ),
                            ),
                            child: const Text('Staff / Admin Access'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
