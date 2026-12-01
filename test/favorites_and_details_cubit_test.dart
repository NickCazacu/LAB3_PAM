import 'package:flutter_test/flutter_test.dart';
import 'package:lab3_pam/logic/appointment/appointment_details_cubit.dart';
import 'package:lab3_pam/logic/favorites/favorites_cubit.dart';

import 'helpers/fake_repository.dart';

void main() {
  group('FavoritesCubit', () {
    test('seeds from JSON only once and toggles', () {
      final doctors = loadAssetData().home.nearbyDoctors;
      final cubit = FavoritesCubit()..seedFrom(doctors);
      expect(cubit.state.ids, {'doctor-006'});

      cubit
        ..toggle('doctor-001')
        ..toggle('doctor-006');
      expect(cubit.state.ids, {'doctor-001'});

      // A reload must not override the user's choices.
      cubit.seedFrom(doctors);
      expect(cubit.state.ids, {'doctor-001'});
    });
  });

  group('AppointmentDetailsCubit', () {
    test('loads initial selection from JSON and books', () async {
      final repo = FakeMedicalRepository();
      final cubit = AppointmentDetailsCubit(repo);
      await cubit.load();

      expect(cubit.state.status, DetailsStatus.success);
      expect(cubit.state.selectedTime?.label, '11.00 AM');
      expect(cubit.state.selectedDate?.label, 'Sun 4');

      cubit
        ..selectTime('10am')
        ..selectDate('tue-6');
      await cubit.book(doctorName: 'Dr.Upul');

      expect(repo.bookings, 1);
      expect(cubit.state.bookingStatus, BookingStatus.success);
      expect(cubit.state.selectedTime?.label, '10.00 AM');
      expect(cubit.state.selectedDate?.label, 'Tue 6');
    });
  });
}
