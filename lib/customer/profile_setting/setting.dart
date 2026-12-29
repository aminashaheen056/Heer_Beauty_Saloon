import 'package:flutter/material.dart';

import '../../models/customer_model.dart';
import '../../services/auth_service.dart';
import '../../services/customer_repository.dart';
import '../../theme/heer_theme.dart';
import '../authentication/logout_helper.dart';
import 'about_screen.dart';
import 'account_security.dart';
import 'contact_us.dart';
import 'help_support_screen.dart';
import 'my_profile.dart';
import 'privacy_policy_screen.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final Color cream = HeerColors.warmCream;
  final Color mocha = HeerColors.darkMocha;

  Widget settingTile({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: HeerColors.softBeige),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 4,
        ),
        title: Text(
          title,
          style: TextStyle(color: mocha, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.uid;

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: Text(
          'Settings',
          style: TextStyle(color: mocha, fontWeight: FontWeight.bold),
        ),
        backgroundColor: cream,
        foregroundColor: mocha,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ACCOUNT',
              style: TextStyle(
                color: mocha,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            settingTile(
              title: 'My Profile',
              subtitle: 'View and edit your personal information',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyProfileScreen()),
              ),
            ),
            settingTile(
              title: 'Account Security',
              subtitle: 'Change your password',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AccountSecurityScreen(),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'PREFERENCES',
              style: TextStyle(
                color: mocha,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            StreamBuilder<CustomerModel?>(
              stream: CustomerRepository.instance.streamCustomer(uid),
              builder: (context, snap) {
                final enabled = snap.data?.notificationsEnabled ?? true;
                return Card(
                  color: Colors.white,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: HeerColors.softBeige),
                  ),
                  child: SwitchListTile(
                    title: Text(
                      'Notifications',
                      style: TextStyle(
                        color: mocha,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text('Enable or disable notifications'),
                    activeTrackColor: HeerColors.dustyRose,
                    value: enabled,
                    onChanged: (value) => CustomerRepository.instance
                        .updateNotificationPreference(value),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),
            Text(
              'SUPPORT & INFORMATION',
              style: TextStyle(
                color: mocha,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            settingTile(
              title: 'Help & Support',
              subtitle: 'Get help with your account and bookings',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
              ),
            ),
            settingTile(
              title: 'Contact Us',
              subtitle: 'Get in touch with our salon',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ContactUsScreen()),
              ),
            ),
            settingTile(
              title: 'About Us',
              subtitle: 'Learn more about HEER Beauty Salon',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              ),
            ),
            settingTile(
              title: 'Privacy Policy',
              subtitle: 'Read our privacy policy',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PrivacyPolicyScreen(),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => confirmLogout(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  side: BorderSide(color: Colors.red.shade300),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Logout'),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                'HEER Beauty Saloon',
                style: TextStyle(
                  color: mocha,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Center(
              child: Text(
                'Version 1.0.0',
                style: TextStyle(
                  color: mocha.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
