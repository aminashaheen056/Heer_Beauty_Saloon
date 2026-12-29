import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:heer_beauty_saloon/customer/authentication/auth_gate.dart';
import 'admin/admin_authentication/staff_login.dart' show StaffLoginScreen;
import 'firebase_options.dart';
import 'theme/heer_theme.dart';
// import 'customer/authentication/login_screen.dart';
// import 'customer/authentication/sign_up_screen.dart';
// import 'customer/authentication/forgot_password.dart';
// import 'customer/authentication/reset-password.dart';
// import 'customer/home/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const HeerBeautySalon());
}

class HeerBeautySalon extends StatelessWidget {
  const HeerBeautySalon({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'HEER Beauty Salon',

      theme: HeerTheme.lightTheme,

      // First screen of application
      // Restored session -> Home, otherwise Welcome / Login
      home: const AuthGate(),
      routes: {
        '/staff-login': (context) => const StaffLoginScreen(),
      },
    );
  }
}
