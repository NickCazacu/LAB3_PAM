import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab3_pam/data/repositories/medical_repository.dart';
import 'package:lab3_pam/logic/home/home_cubit.dart';

import 'helpers/fake_repository.dart';

void main() {
  HomeCubit buildCubit(FakeMedicalRepository repo) =>
      HomeCubit(repo, searchDebounce: Duration.zero);

  List<String> names(HomeState s) =>
      s.visibleDoctors.map((d) => d.name).toList();

  group('HomeCubit', () {
    blocTest<HomeCubit, HomeState>(
      'emits Loading then Success sorted by distance',
      build: () => buildCubit(FakeMedicalRepository()),
      act: (cubit) => cubit.loadData(),
      expect: () => [
        isA<HomeState>().having((s) => s.status, 'status', HomeStatus.loading),
        isA<HomeState>()
            .having((s) => s.status, 'status', HomeStatus.success)
            .having(
              (s) => s.visibleDoctors.first.name,
              'nearest',
              'Dr. Petra Novak',
            ),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'emits Error when the data cannot be loaded',
      build: () => buildCubit(
        FakeMedicalRepository(error: const DataLoadException('boom')),
      ),
      act: (cubit) => cubit.loadData(),
      expect: () => [
        isA<HomeState>().having((s) => s.status, 'status', HomeStatus.loading),
        isA<HomeState>()
            .having((s) => s.status, 'status', HomeStatus.error)
            .having((s) => s.errorMessage, 'message', 'boom'),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'emits Empty when JSON has no doctors',
      build: () => buildCubit(
        FakeMedicalRepository(data: withoutDoctors(loadAssetData())),
      ),
      act: (cubit) => cubit.loadData(),
      skip: 1,
      expect: () => [
        isA<HomeState>().having((s) => s.status, 'status', HomeStatus.empty),
      ],
    );

    test('search matches name and specialty (case-insensitive)', () async {
      final cubit = buildCubit(FakeMedicalRepository());
      await cubit.loadData();

      cubit.searchChanged('DENTAL');
      await Future<void>.delayed(Duration.zero);
      expect(names(cubit.state), ['Dr. Sonja Litel', 'Dr. Kevin Arlo']);

      cubit.searchChanged('nobody-matches');
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.status, HomeStatus.empty);
      await cubit.close();
    });

    test('filters by health service and toggles it off', () async {
      final cubit = buildCubit(FakeMedicalRepository());
      await cubit.loadData();

      cubit.selectService('eye');
      expect(names(cubit.state), ['Dr. Marcus Halden']);

      cubit.selectService('eye');
      expect(cubit.state.serviceId, isNull);
      expect(cubit.state.visibleDoctors.length, 6);
      await cubit.close();
    });

    test('sorts by name ignoring the "Dr." prefix', () async {
      final cubit = buildCubit(FakeMedicalRepository());
      await cubit.loadData();

      cubit.changeSort(DoctorSort.nameAsc);
      expect(names(cubit.state).first, 'Dr. Alina Verdes');

      cubit.changeSort(DoctorSort.nameDesc);
      expect(names(cubit.state).first, 'Dr. Sonja Litel');
      await cubit.close();
    });

    test('clearFilters restores the full list', () async {
      final cubit = buildCubit(FakeMedicalRepository());
      await cubit.loadData();
      cubit.selectService('ear');
      cubit.clearFilters();
      expect(cubit.state.hasActiveFilters, isFalse);
      expect(cubit.state.visibleDoctors.length, 6);
      await cubit.close();
    });
  });
}
