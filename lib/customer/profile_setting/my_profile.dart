import 'package:flutter/material.dart';

import '../../models/customer_model.dart';
import '../../services/auth_service.dart';
import '../../services/customer_repository.dart';
import '../../theme/heer_theme.dart';
import '../widgets/customer_nav_shell.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  final Color cream = HeerColors.warmCream;
  final Color blushPink = HeerColors.dustyRose;
  final Color mocha = HeerColors.darkMocha;
  final Color softBeige = HeerColors.softBeige;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  bool isEditing = false;
  bool isSaving = false;
  bool _hydrated = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Widget profileField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool forceReadOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        readOnly: forceReadOnly || !isEditing,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: softBeige),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: softBeige),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: blushPink, width: 2),
          ),
        ),
      ),
    );
  }

  Future<void> saveProfile() async {
    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Full name is required.')),
      );
      return;
    }

    setState(() => isSaving = true);
    final res = await AuthService.instance.updateOwnProfile(
      fullName: nameController.text.trim(),
      phone: phoneController.text.trim(),
      address: addressController.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      isSaving = false;
      if (res.success) isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          res.success
              ? 'Profile updated in Firestore!'
              : (res.errorMessage ?? 'Could not update profile.'),
        ),
        backgroundColor: res.success ? mocha : Colors.red.shade700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.instance.uid;
    final inShell = CustomerNavScope.maybeOf(context) != null;

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        automaticallyImplyLeading: !inShell,
        title: Text(
          'My Profile',
          style: TextStyle(color: mocha, fontWeight: FontWeight.bold),
        ),
        backgroundColor: cream,
        foregroundColor: mocha,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(isEditing ? Icons.close : Icons.edit, color: mocha),
            onPressed: () => setState(() => isEditing = !isEditing),
          ),
        ],
      ),
      body: StreamBuilder<CustomerModel?>(
        stream: CustomerRepository.instance.streamCustomer(uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting &&
              !snap.hasData &&
              !_hydrated) {
            return Center(
              child: CircularProgressIndicator(color: blushPink),
            );
          }

          final c = snap.data;
          if (!isEditing && c != null) {
            nameController.text = c.fullName;
            emailController.text = c.email;
            phoneController.text = c.phone;
            addressController.text = c.address;
            _hydrated = true;
          } else if (!_hydrated) {
            nameController.text = AuthService.instance.displayName;
            emailController.text = AuthService.instance.email;
            _hydrated = true;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 15),
                CircleAvatar(
                  radius: 55,
                  backgroundColor: softBeige,
                  child: Icon(Icons.person, size: 65, color: mocha),
                ),
                const SizedBox(height: 12),
                Text(
                  nameController.text,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: mocha,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  emailController.text,
                  style: TextStyle(color: mocha, fontSize: 14),
                ),
                const SizedBox(height: 30),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Personal Information',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: mocha,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                profileField(
                  label: 'Full Name',
                  controller: nameController,
                ),
                profileField(
                  label: 'Email Address',
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  forceReadOnly: true,
                ),
                profileField(
                  label: 'Phone Number',
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                ),
                profileField(
                  label: 'Address',
                  controller: addressController,
                ),
                const SizedBox(height: 10),
                if (isEditing)
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : saveProfile,
                      style: HeerButtons.primary(height: 50, radius: 12),
                      child: Text(isSaving ? 'Saving...' : 'Save Changes'),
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
