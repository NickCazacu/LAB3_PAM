import '../datasources/local_json_data_source.dart';
import '../models/models.dart';

class DataLoadException implements Exception {
  const DataLoadException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class MedicalRepository {
  Future<MedicalData> fetchData({bool forceRefresh = false});

  Future<void> bookAppointment({
    required String doctorName,
    required String dateSlotId,
    required String timeSlotId,
  });
}

class JsonMedicalRepository implements MedicalRepository {
  JsonMedicalRepository(this._dataSource);

  final LocalJsonDataSource _dataSource;
  MedicalData? _cache;

  @override
  Future<MedicalData> fetchData({bool forceRefresh = false}) async {
    if (!forceRefresh && _cache != null) return _cache!;
    try {
      final json = await _dataSource.load();
      return _cache = MedicalData.fromJson(json);
    } on FormatException catch (e) {
      throw DataLoadException('Invalid data format: ${e.message}');
    } on TypeError {
      throw const DataLoadException('Unexpected data structure in JSON file');
    } catch (e) {
      throw DataLoadException('Could not load data: $e');
    }
  }

  @override
  Future<void> bookAppointment({
    required String doctorName,
    required String dateSlotId,
    required String timeSlotId,
  }) async {
    // No backend: simulate the request round-trip.
    await Future<void>.delayed(const Duration(milliseconds: 1200));
  }
}
