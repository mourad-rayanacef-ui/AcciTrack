import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/features/location/presentation/widgets/map_preview.dart';
import 'package:mobile/features/location/presentation/widgets/map_tile_strategy.dart';

void main() {
  group('mapPreviewProvider', () {
    test('returns PlaceholderMapPreview in proto flavor even when online', () {
      final container = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv('proto')),
          isOnlineProvider.overrideWith((ref) => true),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(mapPreviewProvider), isA<PlaceholderMapPreview>());
    });

    test('returns PlaceholderMapPreview in dev flavor when offline', () {
      final container = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv('dev')),
          isOnlineProvider.overrideWith((ref) => false),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(mapPreviewProvider), isA<PlaceholderMapPreview>());
    });

    test(
      'returns FlutterMapPreview with OsmNetworkTileStrategy '
      'when online in dev',
      () {
      final container = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv('dev')),
          isOnlineProvider.overrideWith((ref) => true),
        ],
      );
      addTearDown(container.dispose);

      final preview = container.read(mapPreviewProvider);
      expect(preview, isA<FlutterMapPreview>());
      expect(
        (preview as FlutterMapPreview).tileStrategy,
        isA<OsmNetworkTileStrategy>(),
      );
    });
  });
}
