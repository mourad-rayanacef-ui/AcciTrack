import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/dedupe/in_flight_deduper.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/location/application/location_providers.dart';
import 'package:mobile/features/location/data/repositories/fake_geocoding_repository.dart';
import 'package:mobile/features/location/domain/repositories/geocoding_repository.dart';
import 'package:mobile/features/location/domain/services/gps_position_service.dart';
import 'package:mobile/features/location/presentation/widgets/map_tile_strategy.dart';

class _SpyGeocoder implements GeocodingRepository {
  int callCount = 0;

  @override
  Future<Result<String>> reverseGeocode({
    required double lat,
    required double lng,
    String? locale,
  }) async {
    callCount += 1;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return Ok('Resolved ${lat.toStringAsFixed(3)}');
  }
}

class _FailingGpsService implements GpsPositionService {
  @override
  Future<Result<GpsPositionFix>> getCurrentPosition() async {
    return const Err(LocationUnavailableFailure());
  }
}

void main() {
  group('S4.7 LocationPickerController & MapTileStrategy', () {
    test('offline mode keeps coordinates and never calls geocoder', () async {
      final spy = _SpyGeocoder();
      final controller = LocationPickerController(
        params: const LocationPickerParams(),
        geocodingRepo: spy,
        gpsService: _FailingGpsService(),
        initialOffline: true,
        debounceDuration: const Duration(milliseconds: 10),
      );
      addTearDown(controller.dispose);

      expect(controller.state.address, '36.7538, 3.0588');

      controller.onMapMoved(36.7123, 3.1456);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(controller.state.address, '36.7123, 3.1456');
      expect(spy.callCount, 0);
    });

    test('online debounces map moves and respects manual edits', () async {
      final spy = _SpyGeocoder();
      final controller = LocationPickerController(
        params: const LocationPickerParams(),
        geocodingRepo: spy,
        gpsService: _FailingGpsService(),
        initialOffline: false,
        debounceDuration: const Duration(milliseconds: 30),
      );
      addTearDown(controller.dispose);

      // Rapid pan triggers only 1 debounced geocode call.
      controller.onMapMoved(36.71, 3.11);
      controller.onMapMoved(36.72, 3.12);
      controller.onMapMoved(36.73, 3.13);
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(spy.callCount, 1);
      expect(controller.state.address, 'Resolved 36.730');

      // Manual edit prevents geocode overwrite on subsequent pan.
      controller.onAddressEdited('Near Central Hospital');
      controller.onMapMoved(36.74, 3.14);
      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(controller.state.address, 'Near Central Hospital');
      expect(spy.callCount, 1);
    });

    test('GPS failure sets gpsError cleanly', () async {
      final controller = LocationPickerController(
        params: const LocationPickerParams(),
        geocodingRepo: const FakeGeocodingRepository(),
        gpsService: _FailingGpsService(),
        initialOffline: false,
      );
      addTearDown(controller.dispose);

      final ok = await controller.locateCurrentPosition();
      expect(ok, isFalse);
      expect(controller.state.gpsError, 'location_unavailable');
    });

    test(
      'MapTileStrategy picks OfflineFallback for proto/offline and Osm online',
      () async {
      final protoContainer = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv('proto')),
          isOnlineProvider.overrideWith((ref) => true),
        ],
      );
      addTearDown(protoContainer.dispose);
      expect(
        protoContainer.read(mapTileStrategyProvider),
        isA<OfflineFallbackTileStrategy>(),
      );

      final devOfflineContainer = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv('dev')),
          isOnlineProvider.overrideWith((ref) => false),
        ],
      );
      addTearDown(devOfflineContainer.dispose);
      expect(
        devOfflineContainer.read(mapTileStrategyProvider),
        isA<OfflineFallbackTileStrategy>(),
      );

      final devOnlineContainer = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv('dev')),
          isOnlineProvider.overrideWith((ref) => true),
        ],
      );
      addTearDown(devOnlineContainer.dispose);
      expect(
        devOnlineContainer.read(mapTileStrategyProvider),
        isA<OsmNetworkTileStrategy>(),
      );
    });

    test('InFlightDeduper coalesces identical geocode requests', () async {
      final deduper = InFlightDeduper();
      var calls = 0;

      Future<String> action() async {
        calls += 1;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return 'Hydra, Algiers';
      }

      final results = await Future.wait([
        deduper.run('geo:36.743:3.040', action),
        deduper.run('geo:36.743:3.040', action),
      ]);

      expect(results, ['Hydra, Algiers', 'Hydra, Algiers']);
      expect(calls, 1);
    });
  });
}
