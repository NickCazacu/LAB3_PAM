import 'package:flutter_test/flutter_test.dart';
import 'package:lab3_pam/data/models/models.dart';

import 'helpers/fake_repository.dart';

void main() {
  group('MedicalData.fromJson', () {
    late MedicalData data;

    setUp(() => data = loadAssetData());

    test('parses the home screen section', () {
      expect(data.home.user.greeting, 'Hi, Jonathan');
      expect(data.home.hasUnreadNotifications, isTrue);
      expect(data.home.appointment?.doctor.name, 'Dr. Richar Kandowen');
      expect(data.home.healthServices.map((s) => s.id), [
        'tooth',
        'eye',
        'lungs',
        'ear',
      ]);
      expect(data.home.nearbyDoctors, isNotEmpty);
    });

    test('parses the appointment details section', () {
      final details = data.appointmentDetails;
      expect(details.doctor.name, 'Dr.Upul');
      expect(details.doctor.actions.videoCall, isTrue);
      expect(details.payment.amount, 120.0);
      expect(details.workingHours.initialSelectedId, '11am');
      expect(details.date.initialSelectedId, 'sun-4');
      expect(details.bookLabel, 'Book an Appointment');
    });
  });

  group('Doctor', () {
    const doctor = Doctor(
      id: 'x',
      name: 'Dr. Test',
      specialty: 'Test',
      distance: '950 Sigrid Port - 753M from you',
      avatarUrl: '',
    );

    test('parses distance in meters and address', () {
      expect(doctor.distanceInMeters, 753);
      expect(doctor.address, '950 Sigrid Port');
    });

    test('unknown distance is sorted last', () {
      const unknown = Doctor(
        id: 'y',
        name: 'Dr. Y',
        specialty: '',
        distance: 'somewhere',
        avatarUrl: '',
      );
      expect(unknown.distanceInMeters, greaterThan(doctor.distanceInMeters));
    });
  });
}
