import 'package:equatable/equatable.dart';

import 'appointment.dart';
import 'doctor.dart';
import 'health_service.dart';
import 'user_profile.dart';

class HomeData extends Equatable {
  const HomeData({
    required this.user,
    required this.hasUnreadNotifications,
    required this.searchHint,
    required this.appointment,
    required this.healthServices,
    required this.nearbyDoctors,
  });

  final UserProfile user;
  final bool hasUnreadNotifications;
  final String searchHint;
  final Appointment? appointment;
  final List<HealthService> healthServices;
  final List<Doctor> nearbyDoctors;

  factory HomeData.fromJson(Map<String, dynamic> json) {
    final notifications = json['notifications'] as Map<String, dynamic>?;
    final search = json['search'] as Map<String, dynamic>?;
    final appointment = json['appointment'] as Map<String, dynamic>?;
    return HomeData(
      user: UserProfile.fromJson(json['user'] as Map<String, dynamic>),
      hasUnreadNotifications: notifications?['hasUnread'] as bool? ?? false,
      searchHint: search?['hint'] as String? ?? 'Search',
      appointment: appointment == null
          ? null
          : Appointment.fromJson(appointment),
      healthServices: (json['healthServices'] as List<dynamic>? ?? [])
          .map((e) => HealthService.fromJson(e as Map<String, dynamic>))
          .toList(),
      nearbyDoctors: (json['nearbyDoctors'] as List<dynamic>? ?? [])
          .map((e) => Doctor.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
    user,
    hasUnreadNotifications,
    searchHint,
    appointment,
    healthServices,
    nearbyDoctors,
  ];
}
