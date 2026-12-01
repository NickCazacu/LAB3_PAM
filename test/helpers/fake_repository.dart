import 'dart:convert';
import 'dart:io';

import 'package:lab3_pam/data/models/models.dart';
import 'package:lab3_pam/data/repositories/medical_repository.dart';

/// Reads the real JSON asset from disk so tests use the same data as the app.
MedicalData loadAssetData() {
  final raw = File('assets/data/medical_data.json').readAsStringSync();
  return MedicalData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

class FakeMedicalRepository implements MedicalRepository {
  FakeMedicalRepository({MedicalData? data, this.error})
    : data = data ?? loadAssetData();

  final MedicalData data;
  DataLoadException? error;
  int bookings = 0;

  @override
  Future<MedicalData> fetchData({bool forceRefresh = false}) async {
    if (error != null) throw error!;
    return data;
  }

  @override
  Future<void> bookAppointment({
    required String doctorName,
    required String dateSlotId,
    required String timeSlotId,
  }) async {
    bookings++;
  }
}

MedicalData withoutDoctors(MedicalData source) =>
    _copyHome(source, nearbyDoctors: const []);

/// Widget tests have no network: blank icon URLs make tiles use the
/// built-in fallback icon instead of a failing SVG download.
MedicalData withoutRemoteIcons(MedicalData source) => _copyHome(
  source,
  healthServices: [
    for (final s in source.home.healthServices)
      HealthService(id: s.id, name: s.name, iconUrl: ''),
  ],
);

MedicalData _copyHome(
  MedicalData source, {
  List<HealthService>? healthServices,
  List<Doctor>? nearbyDoctors,
}) {
  final home = source.home;
  return MedicalData(
    home: HomeData(
      user: home.user,
      hasUnreadNotifications: home.hasUnreadNotifications,
      searchHint: home.searchHint,
      appointment: home.appointment,
      healthServices: healthServices ?? home.healthServices,
      nearbyDoctors: nearbyDoctors ?? home.nearbyDoctors,
    ),
    appointmentDetails: source.appointmentDetails,
  );
}
