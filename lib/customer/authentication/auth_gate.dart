import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../admin/admin_authentication/dashboard.dart';
import '../../services/auth_service.dart';
import '../widgets/customer_nav_shell.dart';
import 'auth_ui.dart';
import 'welcome_screen.dart';

/// Decides the first screen: a restored session goes straight to Home
/// (or AdminDashboard for Owner/Admin/Staff), otherwise Welcome / Login.
/// Also verifies that a restored session has not been blocked by management.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _cachedUid;
  Future<_ResolvedSession>? _sessionFuture;

  Future<_ResolvedSession> _resolveSession(String uid) async {
    final profile = await AuthService.instance.getCurrentUserProfile();
    if (profile?['blocked'] == true) {
      await AuthService.instance.logout();
      return const _ResolvedSession(role: UserRoles.customer, blocked: true);
    }
    final role = AuthService.instance.normalizeRole(profile?['role'] as String?);
    return _ResolvedSession(role: role, blocked: false);
  }

  Widget _loading() {
    return const Scaffold(
      backgroundColor: AuthColors.cream,
      body: Center(
        child: CircularProgressIndicator(color: AuthColors.blushPink),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.instance.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _loading();
        }
        final user = snapshot.data;
        if (user == null) {
          _cachedUid = null;
          _sessionFuture = null;
          return const WelcomeScreen();
        }
        if (_cachedUid != user.uid || _sessionFuture == null) {
          _cachedUid = user.uid;
          _sessionFuture = _resolveSession(user.uid);
        }
        return FutureBuilder<_ResolvedSession>(
          future: _sessionFuture,
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState == ConnectionState.waiting) {
              return _loading();
            }
            final session = roleSnapshot.data;
            if (session == null || session.blocked) {
              return const WelcomeScreen();
            }
            if (UserRoles.isStaffOrAbove(session.role)) {
              return AdminDashboard(userRole: session.role);
            }
            return const CustomerNavShell();
          },
        );
      },
    );
  }
}

class _ResolvedSession {
  final String role;
  final bool blocked;

  const _ResolvedSession({required this.role, required this.blocked});
}
