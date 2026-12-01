import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/doctor.dart';
import '../data/repositories/medical_repository.dart';
import '../logic/appointment/appointment_details_cubit.dart';
import '../presentation/screens/appointment_details_screen.dart';
import '../presentation/screens/main_shell.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const appointmentDetails = '/appointment-details';
}

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MainShell(),
        );
      case AppRoutes.appointmentDetails:
        // Optional argument: the doctor tapped in the list.
        final doctor = settings.arguments as Doctor?;
        return MaterialPageRoute(
          settings: settings,
          builder: (context) => BlocProvider(
            create: (_) =>
                AppointmentDetailsCubit(context.read<MedicalRepository>())
                  ..load(),
            child: AppointmentDetailsScreen(doctor: doctor),
          ),
        );
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => Scaffold(
            appBar: AppBar(),
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
