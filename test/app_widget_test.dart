import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab3_pam/app.dart';
import 'package:lab3_pam/data/repositories/medical_repository.dart';
import 'package:lab3_pam/presentation/screens/appointment_details_screen.dart';
import 'package:lab3_pam/presentation/widgets/doctor_card.dart';

import 'helpers/fake_repository.dart';

void main() {
  testWidgets('home shows data, filters by service and opens details', (
    tester,
  ) async {
    // Tall phone-like viewport so the lazily built doctor list is on screen.
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final repo = FakeMedicalRepository(
      data: withoutRemoteIcons(loadAssetData()),
    );
    await tester.pumpWidget(MedicalApp(repository: repo));
    await tester.pump();
    await tester.pump();

    expect(find.text('Hi, Jonathan'), findsOneWidget);
    expect(find.byType(DoctorCard), findsWidgets);

    await tester.tap(find.text('Eye'));
    await tester.pump();
    expect(find.text('Dr. Marcus Halden'), findsOneWidget);
    expect(find.text('Dr. Sonja Litel'), findsNothing);

    await tester.tap(find.text('Dr. Marcus Halden'));
    await tester.pumpAndSettle();
    expect(find.byType(AppointmentDetailsScreen), findsOneWidget);
    expect(find.text('Book an Appointment'), findsOneWidget);
  });

  testWidgets('shows error view with retry', (tester) async {
    final repo = FakeMedicalRepository(
      data: withoutRemoteIcons(loadAssetData()),
      error: const DataLoadException('boom'),
    );
    await tester.pumpWidget(MedicalApp(repository: repo));
    await tester.pump();

    expect(find.text('Something went wrong'), findsOneWidget);

    repo.error = null;
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Hi, Jonathan'), findsOneWidget);
  });
}
