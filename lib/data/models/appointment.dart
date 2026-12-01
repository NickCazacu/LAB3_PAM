import 'package:equatable/equatable.dart';

class AppointmentDoctor extends Equatable {
  const AppointmentDoctor({
    required this.name,
    required this.specialty,
    required this.avatarUrl,
  });

  final String name;
  final String specialty;
  final String avatarUrl;

  factory AppointmentDoctor.fromJson(Map<String, dynamic> json) =>
      AppointmentDoctor(
        name: json['name'] as String? ?? '',
        specialty: json['specialty'] as String? ?? '',
        avatarUrl: json['avatarUrl'] as String? ?? '',
      );

  @override
  List<Object?> get props => [name, specialty, avatarUrl];
}

class Appointment extends Equatable {
  const Appointment({
    required this.title,
    required this.date,
    required this.time,
    required this.doctor,
  });

  final String title;
  final String date;
  final String time;
  final AppointmentDoctor doctor;

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
    title: json['title'] as String? ?? '',
    date: json['date'] as String? ?? '',
    time: json['time'] as String? ?? '',
    doctor: AppointmentDoctor.fromJson(json['doctor'] as Map<String, dynamic>),
  );

  @override
  List<Object?> get props => [title, date, time, doctor];
}
