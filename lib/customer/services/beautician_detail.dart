import 'package:flutter/material.dart';

import '../../models/staff_model.dart';
import '../../services/auth_service.dart';
import '../../theme/heer_theme.dart';
import '../appointment/book_appointment.dart';

/// Displays real Firebase details of a registered beautician.
class BeauticianDetailScreen extends StatelessWidget {
  final StaffMemberModel staff;

  const BeauticianDetailScreen({
    super.key,
    required this.staff,
  });

  static const Color cream = HeerColors.warmCream;
  static const Color blushPink = HeerColors.dustyRose;
  static const Color mocha = HeerColors.darkMocha;
  static const Color golden = HeerColors.elegantGold;

  @override
  Widget build(BuildContext context) {
    final available = staff.active && staff.onDuty;

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text(
          'Beautician Details',
          style: TextStyle(color: mocha, fontWeight: FontWeight.bold),
        ),
        backgroundColor: cream,
        elevation: 0,
        iconTheme: const IconThemeData(color: mocha),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: HeerImage(
                  staff.imageUrl,
                  height: 230,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  fallbackIcon: Icons.person,
                  fallbackIconSize: 80,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              staff.name,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: mocha,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              UserRoles.label(staff.role),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: golden,
              ),
            ),
            const SizedBox(height: 20),
            _detailCard(
              icon: Icons.work_outline,
              title: 'Experience',
              value: staff.experience.isEmpty ? 'Experienced' : staff.experience,
            ),
            const SizedBox(height: 12),
            _detailCard(
              icon: Icons.spa_outlined,
              title: 'Specialization',
              value: staff.specialization,
            ),
            const SizedBox(height: 12),
            _detailCard(
              icon: Icons.schedule_outlined,
              title: 'Working Hours',
              value:
                  '${staff.workingDays.join(', ')} • ${staff.startTime} - ${staff.endTime}',
            ),
            const SizedBox(height: 22),
            if (staff.description.isNotEmpty) ...[
              const Text(
                'About Beautician',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: mocha,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                staff.description,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 25),
            ],
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Icon(
                    available ? Icons.check_circle : Icons.pause_circle_filled,
                    color: available ? HeerColors.success : HeerColors.warning,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    available
                        ? 'Available for Appointments'
                        : 'Currently Unavailable',
                    style: const TextStyle(
                      color: mocha,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: available
                    ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                BookAppointmentScreen(staffId: staff.id),
                          ),
                        )
                    : null,
                style: HeerButtons.primary(height: 52, radius: 12),
                child: Text(
                  available ? 'Book Appointment' : 'Currently Unavailable',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: blushPink, size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: mocha,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(value, style: const TextStyle(color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
