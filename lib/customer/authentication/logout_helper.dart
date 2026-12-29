import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../theme/heer_theme.dart';
import 'auth_ui.dart';
import 'welcome_screen.dart';

/// Shows a confirmation dialog, ends the Firebase session and returns
/// the customer to the Welcome screen (clearing the navigation stack)
/// so both Customer Login and Admin / Staff Login portals remain accessible.
Future<void> confirmLogout(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AuthColors.cream,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text(
        'Logout',
        style: TextStyle(
          color: AuthColors.mocha,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: const Text(
        'Are you sure you want to logout? You will be returned to the Welcome Screen.',
        style: TextStyle(color: AuthColors.mocha),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text(
            'Cancel',
            style: TextStyle(
              color: AuthColors.mocha,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ElevatedButton(
          style: HeerButtons.destructive(height: 44, radius: 10),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Logout'),
        ),
      ],
    ),
  );

  if (confirmed != true) return;

  await AuthService.instance.logout();
  if (!context.mounted) return;

  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const WelcomeScreen()),
    (route) => false,
  );
}
