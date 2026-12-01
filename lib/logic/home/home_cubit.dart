import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/models.dart';
import '../../data/repositories/medical_repository.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(
    this._repository, {
    this.searchDebounce = const Duration(milliseconds: 300),
  }) : super(const HomeState());

  final MedicalRepository _repository;
  final Duration searchDebounce;
  Timer? _debounce;

  Future<void> loadData({bool forceRefresh = false}) async {
    // On pull-to-refresh keep the current content visible instead of a spinner.
    if (state.data == null || state.status == HomeStatus.error) {
      emit(
        state.copyWith(status: HomeStatus.loading, errorMessage: () => null),
      );
    }
    try {
      final medicalData = await _repository.fetchData(
        forceRefresh: forceRefresh,
      );
      _applyFilters(
        state.copyWith(data: medicalData.home, errorMessage: () => null),
      );
    } on DataLoadException catch (e) {
      emit(
        state.copyWith(status: HomeStatus.error, errorMessage: () => e.message),
      );
    }
  }

  void searchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(searchDebounce, () {
      _applyFilters(state.copyWith(query: query));
    });
  }

  /// Tapping the selected service again removes the filter.
  void selectService(String? serviceId) {
    final next = serviceId == state.serviceId ? null : serviceId;
    _applyFilters(state.copyWith(serviceId: () => next));
  }

  void changeSort(DoctorSort sort) {
    _applyFilters(state.copyWith(sort: sort));
  }

  void clearFilters() {
    _debounce?.cancel();
    _applyFilters(state.copyWith(query: '', serviceId: () => null));
  }

  void _applyFilters(HomeState next) {
    if (next.data == null) return emit(next);

    final query = next.query.trim().toLowerCase();
    final doctors = next.allDoctors.where((doctor) {
      final matchesService =
          next.serviceId == null || doctor.serviceId == next.serviceId;
      final matchesQuery =
          query.isEmpty ||
          doctor.name.toLowerCase().contains(query) ||
          doctor.specialty.toLowerCase().contains(query) ||
          doctor.address.toLowerCase().contains(query);
      return matchesService && matchesQuery;
    }).toList();

    switch (next.sort) {
      case DoctorSort.nameAsc:
        doctors.sort((a, b) => _sortableName(a).compareTo(_sortableName(b)));
      case DoctorSort.nameDesc:
        doctors.sort((a, b) => _sortableName(b).compareTo(_sortableName(a)));
      case DoctorSort.distance:
        doctors.sort(
          (a, b) => a.distanceInMeters.compareTo(b.distanceInMeters),
        );
    }

    emit(
      next.copyWith(
        status: doctors.isEmpty ? HomeStatus.empty : HomeStatus.success,
        visibleDoctors: doctors,
      ),
    );
  }

  /// "Dr. Sonja Litel" -> "sonja litel", so the title does not affect order.
  static String _sortableName(Doctor d) => d.name
      .replaceFirst(RegExp(r'^dr\.?\s*', caseSensitive: false), '')
      .toLowerCase();

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
