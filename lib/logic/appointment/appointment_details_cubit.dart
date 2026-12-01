import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/models.dart';
import '../../data/repositories/medical_repository.dart';

part 'appointment_details_state.dart';

class AppointmentDetailsCubit extends Cubit<AppointmentDetailsState> {
  AppointmentDetailsCubit(this._repository)
    : super(const AppointmentDetailsState());

  final MedicalRepository _repository;

  Future<void> load() async {
    emit(
      state.copyWith(status: DetailsStatus.loading, errorMessage: () => null),
    );
    try {
      final data = await _repository.fetchData();
      final details = data.appointmentDetails;
      emit(
        state.copyWith(
          status: DetailsStatus.success,
          details: details,
          selectedTimeId: details.workingHours.initialSelectedId,
          selectedDateId: details.date.initialSelectedId,
        ),
      );
    } on DataLoadException catch (e) {
      emit(
        state.copyWith(
          status: DetailsStatus.error,
          errorMessage: () => e.message,
        ),
      );
    }
  }

  void selectTime(String slotId) => emit(
    state.copyWith(selectedTimeId: slotId, bookingStatus: BookingStatus.idle),
  );

  void selectDate(String slotId) => emit(
    state.copyWith(selectedDateId: slotId, bookingStatus: BookingStatus.idle),
  );

  Future<void> book({required String doctorName}) async {
    if (!state.canBook) return;
    emit(state.copyWith(bookingStatus: BookingStatus.inProgress));
    try {
      await _repository.bookAppointment(
        doctorName: doctorName,
        dateSlotId: state.selectedDateId!,
        timeSlotId: state.selectedTimeId!,
      );
      emit(state.copyWith(bookingStatus: BookingStatus.success));
    } catch (e) {
      emit(
        state.copyWith(
          bookingStatus: BookingStatus.failure,
          errorMessage: () => 'Booking failed: $e',
        ),
      );
    }
  }
}
