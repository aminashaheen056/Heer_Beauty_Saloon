import 'package:flutter/material.dart';

import '../../models/salon_settings_model.dart';
import '../../services/salon_settings_repository.dart';
import '../admin_theme.dart';
import '../setup/owner_setup_screen.dart';
import 'staff_login.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  Future<void> _editSalonInfo(SalonSettings current) async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: current.salonName);
    final phone = TextEditingController(text: current.phone);
    final email = TextEditingController(text: current.email);
    final address = TextEditingController(text: current.address);
    final tagline = TextEditingController(text: current.tagline);

    final ok = await AdminUi.formDialog(
      context,
      title: 'Salon Information',
      formKey: formKey,
      fields: (_) => Column(
        children: [
          AdminUi.field(
            name,
            'Salon name',
            validator: AdminUi.validateRequired,
          ),
          AdminUi.field(
            tagline,
            'Tagline',
          ),
          AdminUi.field(
            phone,
            'Contact number',
            keyboardType: TextInputType.phone,
            validator: AdminUi.validateRequired,
          ),
          AdminUi.field(
            email,
            'Contact email',
            keyboardType: TextInputType.emailAddress,
            validator: AdminUi.validateEmail,
          ),
          AdminUi.field(
            address,
            'Address',
            validator: AdminUi.validateRequired,
          ),
        ],
      ),
    );
    if (!ok) return;
    await SalonSettingsRepository.instance.saveSettings(
      current.copyWith(
        salonName: name.text.trim(),
        tagline: tagline.text.trim(),
        phone: phone.text.trim(),
        email: email.text.trim(),
        address: address.text.trim(),
        configuredInfo: true,
        configuredContact: true,
      ),
      auditSummary: 'Updated salon info & contact details',
    );
  }

  Future<void> _pickHours(SalonSettings current, bool opening) async {
    final picked = await AdminUi.pickTime(
      context,
      opening ? current.openingTime : current.closingTime,
    );
    if (picked == null) return;
    await SalonSettingsRepository.instance.saveSettings(
      opening
          ? current.copyWith(openingTime: picked, configuredHours: true)
          : current.copyWith(closingTime: picked, configuredHours: true),
      auditSummary: 'Updated business hours',
    );
  }

  Future<void> _changePassword() async {
    final ok = await AdminUi.changePasswordDialog(context);
    if (ok && mounted) AdminUi.snack(context, 'Password changed successfully');
  }

  Future<void> _logout() async {
    final ok = await AdminUi.confirm(
      context,
      title: 'Logout',
      message: 'Are you sure you want to log out?',
      confirmText: 'Logout',
      danger: true,
    );
    if (ok && mounted) adminLogout(context);
  }

  Widget _switchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: const TextStyle(
          color: AdminColors.mocha,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: AdminColors.mocha.withValues(alpha: 0.7),
        ),
      ),
      value: value,
      activeTrackColor: AdminColors.blushPink,
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar('Salon Settings'),
      body: StreamBuilder<SalonSettings>(
        stream: SalonSettingsRepository.instance.streamSettings(),
        builder: (context, snap) {
          final s = snap.data ?? const SalonSettings();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AdminUi.card(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OwnerSetupScreen()),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.checklist_rtl,
                      color: AdminColors.blushPink,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Owner Initial Setup Wizard',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AdminColors.mocha,
                            ),
                          ),
                          Text(
                            s.setupCompleted
                                ? 'Initial configuration completed • Tap to review'
                                : 'Complete the 14 salon configuration steps',
                            style: TextStyle(
                              fontSize: 12,
                              color: AdminColors.mocha.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AdminColors.mocha),
                  ],
                ),
              ),
              AdminUi.sectionTitle(
                'Salon Information',
                trailing: TextButton.icon(
                  onPressed: () => _editSalonInfo(s),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit'),
                  style: TextButton.styleFrom(
                    foregroundColor: AdminColors.blushPink,
                  ),
                ),
              ),
              AdminUi.card(
                child: Column(
                  children: [
                    AdminUi.infoRow(Icons.storefront, 'Salon', s.salonName),
                    AdminUi.infoRow(Icons.phone, 'Phone', s.phone),
                    AdminUi.infoRow(Icons.email_outlined, 'Email', s.email),
                    AdminUi.infoRow(
                      Icons.location_on_outlined,
                      'Address',
                      s.address,
                    ),
                  ],
                ),
              ),
              AdminUi.sectionTitle('Business Hours & Working Days'),
              AdminUi.card(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _pickHours(s, true),
                            child: Column(
                              children: [
                                const Text(
                                  'Opens',
                                  style: TextStyle(color: AdminColors.mocha),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.openingTime,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AdminColors.blushPink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: AdminColors.softBeige,
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () => _pickHours(s, false),
                            child: Column(
                              children: [
                                const Text(
                                  'Closes',
                                  style: TextStyle(color: AdminColors.mocha),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.closingTime,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AdminColors.blushPink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 22),
                    Wrap(
                      spacing: 6,
                      children: SalonSettings.allWeekDays.map((d) {
                        final on = s.workingDays.contains(d);
                        return FilterChip(
                          label: Text(d),
                          selected: on,
                          showCheckmark: false,
                          selectedColor: AdminColors.blushPink,
                          labelStyle: TextStyle(
                            color: on ? Colors.white : AdminColors.mocha,
                            fontSize: 12,
                          ),
                          onSelected: (v) {
                            final next = Set<String>.from(s.workingDays);
                            if (v) {
                              next.add(d);
                            } else {
                              next.remove(d);
                            }
                            SalonSettingsRepository.instance.saveSettings(
                              s.copyWith(
                                workingDays: SalonSettings.allWeekDays
                                    .where(next.contains)
                                    .toList(),
                                configuredWorkingDays: next.isNotEmpty,
                              ),
                              auditSummary: 'Updated working days',
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              AdminUi.sectionTitle('Booking & Payments'),
              AdminUi.card(
                child: Column(
                  children: [
                    _switchTile(
                      'Online booking',
                      'Allow customers to book appointments from the app',
                      s.onlineBookingEnabled,
                      (v) => SalonSettingsRepository.instance.saveSettings(
                        s.copyWith(onlineBookingEnabled: v),
                        auditSummary: 'Toggled online booking: $v',
                      ),
                    ),
                    const Divider(height: 1),
                    _switchTile(
                      'Auto-confirm appointments',
                      'New customer bookings skip the pending queue',
                      s.autoConfirmAppointments,
                      (v) => SalonSettingsRepository.instance.saveSettings(
                        s.copyWith(autoConfirmAppointments: v),
                        auditSummary: 'Toggled auto-confirm: $v',
                      ),
                    ),
                    const Divider(height: 1),
                    _switchTile(
                      'Accept cash at salon',
                      'Show "Cash at Salon" as a payment option',
                      s.acceptCash,
                      (v) => SalonSettingsRepository.instance.saveSettings(
                        s.copyWith(acceptCash: v),
                        auditSummary: 'Toggled accept cash: $v',
                      ),
                    ),
                    const Divider(height: 1),
                    _switchTile(
                      'Push notifications',
                      'Notify customers about booking updates',
                      s.pushNotificationsEnabled,
                      (v) => SalonSettingsRepository.instance.saveSettings(
                        s.copyWith(pushNotificationsEnabled: v),
                        auditSummary: 'Toggled notifications: $v',
                      ),
                    ),
                  ],
                ),
              ),
              AdminUi.sectionTitle('Security'),
              AdminUi.card(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.lock_reset,
                        color: AdminColors.golden,
                      ),
                      title: const Text(
                        'Change password',
                        style: TextStyle(color: AdminColors.mocha),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: AdminColors.mocha,
                      ),
                      onTap: _changePassword,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.logout, color: AdminColors.red),
                      title: const Text(
                        'Logout',
                        style: TextStyle(color: AdminColors.red),
                      ),
                      onTap: _logout,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }
}
