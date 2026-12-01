import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/doctor.dart';

class FavoritesState extends Equatable {
  const FavoritesState({this.ids = const {}, this.seeded = false});

  final Set<String> ids;

  /// Whether the initial `isFavorite` values from JSON were already applied.
  final bool seeded;

  bool contains(String doctorId) => ids.contains(doctorId);

  @override
  List<Object?> get props => [ids, seeded];
}

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit() : super(const FavoritesState());

  /// Applies the `isFavorite` flags from JSON once; later reloads keep the
  /// user's own choices.
  void seedFrom(List<Doctor> doctors) {
    if (state.seeded) return;
    emit(
      FavoritesState(
        ids: {
          ...state.ids,
          for (final d in doctors)
            if (d.isFavorite) d.id,
        },
        seeded: true,
      ),
    );
  }

  void toggle(String doctorId) {
    final ids = Set<String>.of(state.ids);
    if (!ids.remove(doctorId)) ids.add(doctorId);
    emit(FavoritesState(ids: ids, seeded: state.seeded));
  }
}
