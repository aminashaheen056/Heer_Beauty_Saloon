import 'package:flutter/material.dart';

import '../../models/salon_settings_model.dart';
import '../../services/auth_service.dart';
import '../../services/notification_repository.dart';
import '../../services/salon_settings_repository.dart';
import '../../theme/heer_theme.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController messageController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    nameController.text = AuthService.instance.displayName;
    emailController.text = AuthService.instance.email;
  }

  Future<void> sendMessage() async {
    if (!formKey.currentState!.validate() || _sending) return;
    setState(() => _sending = true);
    final res = await NotificationRepository.instance.submitContactMessage(
      userId: AuthService.instance.uid,
      name: nameController.text,
      email: emailController.text,
      message: messageController.text,
    );
    if (!mounted) return;
    setState(() => _sending = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          res.success
              ? 'Your message has been submitted!'
              : (res.errorMessage ?? 'Could not send message.'),
        ),
        backgroundColor:
            res.success ? HeerColors.darkMocha : HeerColors.destructive,
      ),
    );
    if (res.success) messageController.clear();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    messageController.dispose();
    super.dispose();
  }

  Widget contactInfo({required String title, required String value}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: HeerColors.softBeige),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: HeerColors.elegantGold,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value.isEmpty ? 'Not configured yet' : value,
            style: const TextStyle(
              color: HeerColors.darkMocha,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HeerColors.warmCream,
      appBar: AppBar(
        title: const Text(
          'Contact Us',
          style: TextStyle(
            color: HeerColors.darkMocha,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: HeerColors.warmCream,
        elevation: 0,
        iconTheme: const IconThemeData(color: HeerColors.darkMocha),
      ),
      body: StreamBuilder<SalonSettings>(
        stream: SalonSettingsRepository.instance.streamSettings(),
        builder: (context, snap) {
          final settings = snap.data ?? const SalonSettings();
          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.asset(
                    'assets/images/salon_interior.png',
                    width: double.infinity,
                    height: 170,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Contact Information',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: HeerColors.darkMocha,
                  ),
                ),
                const SizedBox(height: 14),
                contactInfo(title: 'Phone Number', value: settings.phone),
                contactInfo(title: 'Email Address', value: settings.email),
                contactInfo(title: 'Salon Address', value: settings.address),
                const SizedBox(height: 12),
                const Text(
                  'Opening Hours',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: HeerColors.darkMocha,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: HeerColors.softBeige),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            settings.workingDays.isEmpty
                                ? 'Working Days'
                                : settings.workingDays.join(', '),
                          ),
                          Text(
                            '${settings.openingTime} - ${settings.closingTime}',
                            style: const TextStyle(
                              color: HeerColors.darkMocha,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Send Us a Message',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: HeerColors.darkMocha,
                  ),
                ),
                const SizedBox(height: 16),
                Form(
                  key: formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration:
                            const InputDecoration(labelText: 'Your Name'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter your name'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: emailController,
                        decoration:
                            const InputDecoration(labelText: 'Email Address'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter your email'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: messageController,
                        maxLines: 4,
                        decoration:
                            const InputDecoration(labelText: 'Your Message'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter your message'
                            : null,
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _sending ? null : sendMessage,
                          style: HeerButtons.primary(height: 50, radius: 12),
                          child: Text(_sending ? 'Sending...' : 'Send Message'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}
