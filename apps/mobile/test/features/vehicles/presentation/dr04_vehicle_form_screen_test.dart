import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/vehicles/presentation/screens/dr04_vehicle_form_screen.dart';

Widget _buildDr04App({
  String? vehicleId,
}) {
  final router = GoRouter(
    initialLocation: '/settings/vehicles/edit',
    routes: [
      GoRoute(
        path: '/settings/vehicles/edit',
        builder: (context, state) =>
            Dr04VehicleFormScreen(vehicleId: vehicleId),
      ),
    ],
  );

  return ProviderScope(
    child: MaterialApp.router(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    ),
  );
}

void main() {
  group('DR-04 Vehicle Form Screen', () {
    testWidgets('renders Add vehicle form with all input fields',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildDr04App());
      await tester.pumpAndSettle();

      expect(find.text('Add a vehicle'), findsOneWidget);
      expect(find.text('Plate number'), findsOneWidget);
      expect(find.text('Make'), findsOneWidget);
      expect(find.text('Model'), findsOneWidget);
      expect(find.text('Year'), findsOneWidget);
      expect(find.text('Insurance company'), findsOneWidget);
      expect(find.text('Policy number'), findsOneWidget);
      expect(find.text('Policy expires'), findsOneWidget);
      expect(find.text('Primary vehicle'), findsOneWidget);
      expect(find.text('Save vehicle'), findsOneWidget);
    });

    testWidgets('validation highlights required fields on empty form',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildDr04App());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save vehicle'));
      await tester.pumpAndSettle();

      expect(
        find.text('Please enter a valid plate (e.g. 12345 116 16)'),
        findsOneWidget,
      );
      expect(find.text('Make is required'), findsOneWidget);
      expect(find.text('Model is required'), findsOneWidget);
    });

    testWidgets('populates fields when vehicleId is provided for editing',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildDr04App(vehicleId: 'veh_01'));
      await tester.pumpAndSettle();

      expect(find.text('Edit vehicle'), findsOneWidget);
      expect(find.text('Renault'), findsNWidgets(2));
      expect(find.text('Clio'), findsNWidgets(2));
      expect(find.text('2021'), findsNWidgets(2));
      expect(find.text('POL-2024-9871'), findsOneWidget);
    });
  });
}
