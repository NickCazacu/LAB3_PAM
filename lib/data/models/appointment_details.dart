import 'package:equatable/equatable.dart';

class ContactActions extends Equatable {
  const ContactActions({
    this.message = false,
    this.call = false,
    this.videoCall = false,
  });

  final bool message;
  final bool call;
  final bool videoCall;

  factory ContactActions.fromJson(Map<String, dynamic>? json) => ContactActions(
    message: json?['message'] as bool? ?? false,
    call: json?['call'] as bool? ?? false,
    videoCall: json?['videoCall'] as bool? ?? false,
  );

  @override
  List<Object?> get props => [message, call, videoCall];
}

class ClinicDoctor extends Equatable {
  const ClinicDoctor({
    required this.name,
    required this.clinic,
    required this.avatarUrl,
    required this.actions,
  });

  final String name;
  final String clinic;
  final String avatarUrl;
  final ContactActions actions;

  factory ClinicDoctor.fromJson(Map<String, dynamic> json) => ClinicDoctor(
    name: json['name'] as String? ?? '',
    clinic: json['clinic'] as String? ?? '',
    avatarUrl: json['avatarUrl'] as String? ?? '',
    actions: ContactActions.fromJson(json['actions'] as Map<String, dynamic>?),
  );

  @override
  List<Object?> get props => [name, clinic, avatarUrl, actions];
}

class Payment extends Equatable {
  const Payment({
    required this.label,
    required this.amount,
    required this.currency,
    required this.formatted,
  });

  final String label;
  final double amount;
  final String currency;
  final String formatted;

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
    label: json['label'] as String? ?? 'Payment',
    amount: (json['amount'] as num? ?? 0).toDouble(),
    currency: json['currency'] as String? ?? '',
    formatted: json['formatted'] as String? ?? '',
  );

  @override
  List<Object?> get props => [label, amount, currency, formatted];
}

class Slot extends Equatable {
  const Slot({required this.id, required this.label, this.selected = false});

  final String id;
  final String label;
  final bool selected;

  factory Slot.fromJson(Map<String, dynamic> json) => Slot(
    id: json['id'] as String,
    label: json['label'] as String? ?? '',
    selected: json['selected'] as bool? ?? false,
  );

  @override
  List<Object?> get props => [id, label, selected];
}

class SlotGroup extends Equatable {
  const SlotGroup({
    required this.title,
    required this.showAll,
    required this.slots,
  });

  final String title;
  final bool showAll;
  final List<Slot> slots;

  /// Id of the slot marked as selected in JSON (falls back to the first one).
  String? get initialSelectedId =>
      (slots.where((s) => s.selected).firstOrNull ?? slots.firstOrNull)?.id;

  factory SlotGroup.fromJson(Map<String, dynamic> json) => SlotGroup(
    title: json['title'] as String? ?? '',
    showAll: json['showAll'] as bool? ?? false,
    slots: (json['slots'] as List<dynamic>? ?? [])
        .map((e) => Slot.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  @override
  List<Object?> get props => [title, showAll, slots];
}

class AppointmentDetails extends Equatable {
  const AppointmentDetails({
    required this.title,
    required this.doctor,
    required this.payment,
    required this.detailsTitle,
    required this.description,
    required this.workingHours,
    required this.date,
    required this.bookLabel,
    required this.bookEnabled,
  });

  final String title;
  final ClinicDoctor doctor;
  final Payment payment;
  final String detailsTitle;
  final String description;
  final SlotGroup workingHours;
  final SlotGroup date;
  final String bookLabel;
  final bool bookEnabled;

  factory AppointmentDetails.fromJson(Map<String, dynamic> json) {
    final details = json['details'] as Map<String, dynamic>? ?? const {};
    final actions = json['actions'] as Map<String, dynamic>? ?? const {};
    final book =
        actions['bookAppointment'] as Map<String, dynamic>? ?? const {};
    return AppointmentDetails(
      title: json['title'] as String? ?? '',
      doctor: ClinicDoctor.fromJson(json['doctor'] as Map<String, dynamic>),
      payment: Payment.fromJson(json['payment'] as Map<String, dynamic>),
      detailsTitle: details['title'] as String? ?? 'Details',
      description: details['description'] as String? ?? '',
      workingHours: SlotGroup.fromJson(
        json['workingHours'] as Map<String, dynamic>,
      ),
      date: SlotGroup.fromJson(json['date'] as Map<String, dynamic>),
      bookLabel: book['label'] as String? ?? 'Book',
      bookEnabled: book['enabled'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [
    title,
    doctor,
    payment,
    detailsTitle,
    description,
    workingHours,
    date,
    bookLabel,
    bookEnabled,
  ];
}
