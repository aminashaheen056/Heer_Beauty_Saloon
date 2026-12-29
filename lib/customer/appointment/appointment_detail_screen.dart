import 'package:flutter/material.dart';

import '../../models/appointment_model.dart';
import '../../services/appointment_repository.dart';
import '../../services/auth_service.dart';
import '../../theme/heer_theme.dart';
import '../appointment/book_appointment.dart';

/// Redirects cleanly to the live Firestore-backed [BookAppointmentScreen].
class AppointmentDetailScreen extends StatelessWidget {
  final String serviceName;
  final String price;
  final String imagePath;

  const AppointmentDetailScreen({
    super.key,
    this.serviceName = '',
    this.price = '',
    this.imagePath = '',
  });

  @override
  Widget build(BuildContext context) {
    return BookAppointmentScreen(
      serviceName: serviceName.isEmpty ? null : serviceName,
      image: imagePath.isEmpty ? null : imagePath,
    );
  }
}

/// Kept for reference when inspecting appointment deletion or updates.
Future<bool> cancelOrDeleteCustomerAppointment(
  BuildContext context,
  AppointmentModel appointment,
) async {
  final res =
      await AppointmentRepository.instance.deleteAppointment(appointment.id);
  if (!context.mounted) return res.success;
  if (!res.success && AuthService.instance.currentUser != null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res.errorMessage ?? 'Could not remove appointment.'),
        backgroundColor: HeerColors.destructive,
      ),
    );
  }
  return res.success;
}
