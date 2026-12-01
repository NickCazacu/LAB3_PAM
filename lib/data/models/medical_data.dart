import 'appointment_details.dart';
import 'home_data.dart';

/// Root object of `assets/data/medical_data.json`.
class MedicalData {
  const MedicalData({required this.home, required this.appointmentDetails});

  final HomeData home;
  final AppointmentDetails appointmentDetails;

  factory MedicalData.fromJson(Map<String, dynamic> json) => MedicalData(
    home: HomeData.fromJson(json['homeScreen'] as Map<String, dynamic>),
    appointmentDetails: AppointmentDetails.fromJson(
      json['appointmentDetails'] as Map<String, dynamic>,
    ),
  );
}
