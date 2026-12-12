import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/location/application/location_providers.dart';
import 'package:mobile/features/location/domain/repositories/geocoding_repository.dart';
import 'package:mobile/features/location/domain/services/gps_position_service.dart';
import 'package:mobile/features/location/presentation/screens/dr14_location_picker_screen.dart';

class _StubGpsService implements GpsPositionService {
  const _StubGpsService(this.fix);
  final GpsPositionFix fix;

  @override
  Future<Result<GpsPositionFix>> getCurrentPosition() async => Ok(fix);
}

class _CountingGeocodingRepo implements GeocodingRepository {
  int calls = 0;

  @override
  Future<Result<String>> reverseGeocode({
    required double lat,
    required double lng,
    String? locale,
  }) async {
    calls += 1;
    return Ok('Mock Street (${lat.toStringAsFixed(2)})');
  }
}

void main() {
  Widget buildTestableWidget({
    required bool isOnline,
    GpsPositionService? gpsService,
    GeocodingRepository? geocodingRepo,
  }) {
    return ProviderScope(
      overrides: [
        isOnlineProvider.overrideWith((ref) => isOnline),
        if (gpsService != null)
          gpsPositionServiceProvider.overrideWithValue(gpsService),
        if (geocodingRepo != null)
          geocodingRepositoryProvider.overrideWithValue(geocodingRepo),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: Dr14LocationPickerScreen(),
      ),
    );
  }

  group('DR-14 Location Picker Screen', () {
    testWidgets('renders PlaceholderMapPreview, GPS badge and confirm button',
        (tester) async {
      await tester.pumpWidget(buildTestableWidget(isOnline: true));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('placeholder_map_preview')),
        findsOneWidget,
      );
      expect(find.text('Accident location'), findsOneWidget);
      expect(find.text('GPS ±8 m'), findsOneWidget);
      expect(find.text('Use this location'), findsOneWidget);
      expect(find.text('Drag the map to place the pin'), findsOneWidget);
      expect(find.text('Address'), findsOneWidget);
    });

    testWidgets('editable address + Use this location returns payload map', (
      tester,
    ) async {
      Map<String, dynamic>? picked;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            isOnlineProvider.overrideWith((ref) => false),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    final route = MaterialPageRoute<Map<String, dynamic>>(
                      builder: (_) => const Dr14LocationPickerScreen(),
                    );
                    picked = await Navigator.of(context).push(route);
                  },
                  child: const Text('Pick'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Pick'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Ben Aknoun');
      await tester.pump();
      await tester.tap(find.text('Use this location'));
      await tester.pumpAndSettle();

      expect(picked, isNotNull);
      expect(picked!['lat'], closeTo(36.7538, 0.001));
      expect(picked!['lng'], closeTo(3.0588, 0.001));
      expect(picked!['address'], 'Ben Aknoun');
      expect(picked!['accuracyM'], 8.0);
    });

    testWidgets('offline mode shows coordinates only and skips reverseGeocode',
        (tester) async {
      final geocoder = _CountingGeocodingRepo();
      await tester.pumpWidget(
        buildTestableWidget(isOnline: false, geocodingRepo: geocoder),
      );
      await tester.pumpAndSettle();

      expect(find.text('Offline · coordinates only'), findsOneWidget);
      expect(find.text('36.7538, 3.0588'), findsOneWidget);
      expect(geocoder.calls, 0);
    });

    testWidgets('tapping recenter queries GPS and resolves new address',
        (tester) async {
      final geocoder = _CountingGeocodingRepo();
      await tester.pumpWidget(
        buildTestableWidget(
          isOnline: true,
          gpsService: const _StubGpsService(
            GpsPositionFix(lat: 35.6971, lng: -0.6308, accuracyM: 5),
          ),
          geocodingRepo: geocoder,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.my_location));
      await tester.pumpAndSettle();

      expect(find.text('GPS ±5 m'), findsOneWidget);
      expect(find.text('Mock Street (35.70)'), findsOneWidget);
      expect(geocoder.calls, 1);
    });
  });
}
