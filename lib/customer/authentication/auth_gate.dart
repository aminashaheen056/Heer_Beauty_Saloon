import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../admin/admin_authentication/dashboard.dart';
import '../../services/auth_service.dart';
import '../widgets/customer_nav_shell.dart';
import 'auth_ui.dart';
import 'welcome_screen.dart';

/// Decides the first screen: a restored session goes straight to Home
/// (or AdminDashboard for Owner/Admin/Staff), otherwise Welcome / Login.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.instance.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AuthColors.cream,
            body: Center(
              child: CircularProgressIndicator(color: AuthColors.blushPink),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const WelcomeScreen();
        }
        return FutureBuilder<String>(
          future: AuthService.instance.getCurrentUserRole(),
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                backgroundColor: AuthColors.cream,
                body: Center(
                  child: CircularProgressIndicator(color: AuthColors.blushPink),
                ),
              );
            }
            final role = roleSnapshot.data ?? UserRoles.customer;
            if (UserRoles.isStaffOrAbove(role)) {
              return AdminDashboard(userRole: role);
            }
            return const CustomerNavShell();
          },
        );
      },
    );
  }
}
