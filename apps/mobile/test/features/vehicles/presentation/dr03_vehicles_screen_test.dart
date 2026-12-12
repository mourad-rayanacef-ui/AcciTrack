import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/features/home/application/home_providers.dart';
import 'package:mobile/features/vehicles/data/repositories/fake_vehicles_repository.dart';
import 'package:mobile/features/vehicles/presentation/screens/dr03_vehicles_screen.dart';

Widget _buildDr03App({
  ProviderContainer? container,
  bool isOffline = false,
}) {
  final router = GoRouter(
    initialLocation: '/settings/vehicles',
    routes: [
      GoRoute(
        path: '/settings/vehicles',
        builder: (context, state) => const Dr03VehiclesScreen(),
      ),
    ],
  );

  return UncontrolledProviderScope(
    container: container ??
        ProviderContainer(
          overrides: [
            isOfflineProvider.overrideWith((ref) => isOffline),
          ],
        ),
    child: MaterialApp.router(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    ),
  );
}

void main() {
  group('DR-03 My Vehicles Screen (read-only company-managed)', () {
    testWidgets('renders header and seeded vehicles without add/edit controls',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildDr03App());
      await tester.pumpAndSettle();

      expect(find.text('My vehicles'), findsOneWidget);
      expect(find.text('Used to check your photos'), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsNothing);
      expect(find.byIcon(Icons.more_vert_rounded), findsNothing);

      // Verify seeded vehicles appear
      expect(find.text('Renault Clio'), findsOneWidget);
      expect(find.text('Peugeot 208'), findsOneWidget);
      expect(find.text('Primary'), findsOneWidget);
      expect(find.text('Policy verified'), findsNWidgets(2));
    });

    testWidgets('shows empty state without add button when no vehicles exist',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final seed = SeedData()..vehicleRegistry.clear();
      final container = ProviderContainer(
        overrides: [
          vehiclesRepositoryProvider
              .overrideWithValue(FakeVehiclesRepository(seed)),
        ],
      );

      await tester.pumpWidget(_buildDr03App(container: container));
      await tester.pumpAndSettle();

      expect(find.text('No vehicles yet'), findsOneWidget);
      expect(find.text('Add a vehicle'), findsNothing);
    });

    testWidgets('shows offline banner when offline', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildDr03App(isOffline: true));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'You are currently offline. Actions will be synced when connected.',
        ),
        findsOneWidget,
      );
    });
  });
}
