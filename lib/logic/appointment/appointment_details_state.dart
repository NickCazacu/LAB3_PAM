part of 'appointment_details_cubit.dart';

enum DetailsStatus { loading, success, error }

enum BookingStatus { idle, inProgress, success, failure }

class AppointmentDetailsState extends Equatable {
  const AppointmentDetailsState({
    this.status = DetailsStatus.loading,
    this.details,
    this.selectedTimeId,
    this.selectedDateId,
    this.bookingStatus = BookingStatus.idle,
    this.errorMessage,
  });

  final DetailsStatus status;
  final AppointmentDetails? details;
  final String? selectedTimeId;
  final String? selectedDateId;
  final BookingStatus bookingStatus;
  final String? errorMessage;

  Slot? get selectedTime => details?.workingHours.slots
      .where((s) => s.id == selectedTimeId)
      .firstOrNull;

  Slot? get selectedDate =>
      details?.date.slots.where((s) => s.id == selectedDateId).firstOrNull;

  bool get canBook =>
      details != null &&
      details!.bookEnabled &&
      selectedTimeId != null &&
      selectedDateId != null &&
      bookingStatus != BookingStatus.inProgress;

  AppointmentDetailsState copyWith({
    DetailsStatus? status,
    AppointmentDetails? details,
    String? selectedTimeId,
    String? selectedDateId,
    BookingStatus? bookingStatus,
    String? Function()? errorMessage,
  }) {
    return AppointmentDetailsState(
      status: status ?? this.status,
      details: details ?? this.details,
      selectedTimeId: selectedTimeId ?? this.selectedTimeId,
      selectedDateId: selectedDateId ?? this.selectedDateId,
      bookingStatus: bookingStatus ?? this.bookingStatus,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    details,
    selectedTimeId,
    selectedDateId,
    bookingStatus,
    errorMessage,
  ];
}
