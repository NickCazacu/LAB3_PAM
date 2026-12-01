import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/medical_repository.dart';
import 'logic/favorites/favorites_cubit.dart';
import 'logic/home/home_cubit.dart';

class MedicalApp extends StatelessWidget {
  const MedicalApp({super.key, required this.repository});

  final MedicalRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<MedicalRepository>.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => HomeCubit(repository)..loadData()),
          BlocProvider(create: (_) => FavoritesCubit()),
        ],
        // Initial favorites come from the `isFavorite` flags in the JSON.
        child: BlocListener<HomeCubit, HomeState>(
          listenWhen: (prev, curr) =>
              prev.data != curr.data && curr.data != null,
          listener: (context, state) =>
              context.read<FavoritesCubit>().seedFrom(state.allDoctors),
          child: MaterialApp(
            title: 'MediCare',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            initialRoute: AppRoutes.home,
            onGenerateRoute: AppRouter.onGenerateRoute,
          ),
        ),
      ),
    );
  }
}
