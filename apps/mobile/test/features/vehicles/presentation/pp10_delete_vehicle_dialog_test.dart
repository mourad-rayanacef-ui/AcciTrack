import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';
import 'package:mobile/features/vehicles/presentation/widgets/pp10_delete_vehicle_dialog.dart';

void main() {
  final testVehicle = Vehicle(
    id: 'veh_test',
    ownerUid: 'usr_01',
    plate: '12345 116 16',
    make: 'Renault',
    model: 'Clio',
    year: 2021,
    insurerId: 'ins_saa',
    insurerName: 'SAA Assurances',
    policyNumber: 'POL-100',
    policyExpiry: DateTime.now().add(const Duration(days: 90)),
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  Widget buildDialog({VoidCallback? onConfirm}) {
    return MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: Pp10DeleteVehicleDialog(
          vehicle: testVehicle,
          onConfirm: onConfirm,
        ),
      ),
    );
  }

  group('PP-10 Delete Vehicle Dialog', () {
    testWidgets('renders title, vehicle details message, and buttons',
        (tester) async {
      await tester.pumpWidget(buildDialog());
      await tester.pumpAndSettle();

      expect(find.text('Delete this vehicle?'), findsOneWidget);
      expect(
        find.text(
          'Renault Clio 2021 · 12345 116 16 will be removed'
          ' from your garage. Vehicles with an open claim'
          ' cannot be deleted.',
        ),
        findsOneWidget,
      );
      expect(find.text('Delete vehicle'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('tapping Delete vehicle triggers onConfirm callback',
        (tester) async {
      var confirmed = false;
      await tester.pumpWidget(
        buildDialog(onConfirm: () => confirmed = true),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete vehicle'));
      await tester.pumpAndSettle();

      expect(confirmed, isTrue);
    });
  });
}
