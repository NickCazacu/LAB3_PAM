import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/models.dart';
import '../../logic/appointment/appointment_details_cubit.dart';
import '../../logic/favorites/favorites_cubit.dart';
import '../widgets/contact_action_button.dart';
import '../widgets/favorite_button.dart';
import '../widgets/network_avatar.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_header.dart';
import '../widgets/slot_selector.dart';
import '../widgets/state_views.dart';

/// Details + booking page. When [doctor] is `null` the doctor described in the
/// `appointmentDetails` section of the JSON is shown.
class AppointmentDetailsScreen extends StatelessWidget {
  const AppointmentDetailsScreen({super.key, this.doctor});

  final Doctor? doctor;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AppointmentDetailsCubit, AppointmentDetailsState>(
      listenWhen: (prev, curr) => prev.bookingStatus != curr.bookingStatus,
      listener: _onBookingChanged,
      builder: (context, state) {
        final details = state.details;
        return Scaffold(
          appBar: AppBar(
            title: Text(details?.title ?? 'Appointment'),
            actions: [
              if (doctor != null)
                BlocBuilder<FavoritesCubit, FavoritesState>(
                  builder: (context, favorites) => FavoriteButton(
                    isFavorite: favorites.contains(doctor!.id),
                    onPressed: () =>
                        context.read<FavoritesCubit>().toggle(doctor!.id),
                  ),
                ),
            ],
          ),
          body: switch (state.status) {
            DetailsStatus.loading => const LoadingView(),
            DetailsStatus.error => ErrorView(
              message: state.errorMessage ?? 'Unknown error',
              onRetry: () => context.read<AppointmentDetailsCubit>().load(),
            ),
            DetailsStatus.success => _DetailsContent(
              state: state,
              details: details!,
              doctor: doctor,
            ),
          },
          bottomNavigationBar: details == null
              ? null
              : SafeArea(
                  minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: PrimaryButton(
                    label: details.bookLabel,
                    isLoading: state.bookingStatus == BookingStatus.inProgress,
                    onPressed: state.canBook
                        ? () => context.read<AppointmentDetailsCubit>().book(
                            doctorName: _doctorName(details),
                          )
                        : null,
                  ),
                ),
        );
      },
    );
  }

  String _doctorName(AppointmentDetails details) =>
      doctor?.name ?? details.doctor.name;

  void _onBookingChanged(BuildContext context, AppointmentDetailsState state) {
    switch (state.bookingStatus) {
      case BookingStatus.success:
        showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            icon: const Icon(
              Icons.check_circle_rounded,
              color: AppColors.primary,
              size: 48,
            ),
            title: const Text('Appointment booked'),
            content: Text(
              'Your appointment with ${_doctorName(state.details!)} is set for '
              '${state.selectedDate?.label} at ${state.selectedTime?.label}.',
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      case BookingStatus.failure:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.errorMessage ?? 'Booking failed')),
        );
      case BookingStatus.idle:
      case BookingStatus.inProgress:
        break;
    }
  }
}

class _DetailsContent extends StatelessWidget {
  const _DetailsContent({
    required this.state,
    required this.details,
    required this.doctor,
  });

  final AppointmentDetailsState state;
  final AppointmentDetails details;
  final Doctor? doctor;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AppointmentDetailsCubit>();
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        _DoctorProfileCard(details: details, doctor: doctor),
        const SizedBox(height: 16),
        _PaymentTile(payment: details.payment),
        const SizedBox(height: 24),
        SectionHeader(title: details.detailsTitle),
        const SizedBox(height: 8),
        Text(details.description, style: textTheme.bodyMedium),
        const SizedBox(height: 24),
        SlotSelector(
          group: details.workingHours,
          selectedId: state.selectedTimeId,
          onSelected: cubit.selectTime,
        ),
        const SizedBox(height: 24),
        SlotSelector(
          group: details.date,
          selectedId: state.selectedDateId,
          onSelected: cubit.selectDate,
        ),
      ],
    );
  }
}

class _DoctorProfileCard extends StatelessWidget {
  const _DoctorProfileCard({required this.details, required this.doctor});

  final AppointmentDetails details;
  final Doctor? doctor;

  @override
  Widget build(BuildContext context) {
    final name = doctor?.name ?? details.doctor.name;
    final subtitle = doctor?.specialty ?? details.doctor.clinic;
    final avatarUrl = doctor?.avatarUrl ?? details.doctor.avatarUrl;
    final actions = details.doctor.actions;

    final avatar = NetworkAvatar(
      url: avatarUrl,
      fallbackText: name,
      size: 120,
      borderRadius: 28,
    );

    void notify(String text) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          doctor == null
              ? avatar
              : Hero(tag: 'doctor-avatar-${doctor!.id}', child: avatar),
          const SizedBox(height: 14),
          Text(name, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (doctor != null) ...[
            const SizedBox(height: 4),
            Text(
              doctor!.distance,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 16,
            children: [
              if (actions.message)
                ContactActionButton(
                  icon: Icons.chat_bubble_outline_rounded,
                  tooltip: 'Message',
                  onPressed: () => notify('Opening chat with $name...'),
                ),
              if (actions.call)
                ContactActionButton(
                  icon: Icons.call_outlined,
                  tooltip: 'Call',
                  onPressed: () => notify('Calling $name...'),
                ),
              if (actions.videoCall)
                ContactActionButton(
                  icon: Icons.videocam_outlined,
                  tooltip: 'Video call',
                  onPressed: () => notify('Starting video call with $name...'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({required this.payment});

  final Payment payment;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Icons.payments_outlined, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              payment.label,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Text(
            payment.formatted,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
