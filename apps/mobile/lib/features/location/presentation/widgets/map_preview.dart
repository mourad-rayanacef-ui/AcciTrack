import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/features/location/presentation/widgets/map_tile_strategy.dart';

abstract interface class MapPreview {
  Widget buildPreview({
    required double lat,
    required double lng,
    required void Function(double lat, double lng) onCenterChanged,
    MapController? mapController,
  });

  void moveTo({
    required double lat,
    required double lng,
    MapController? mapController,
  });
}

final class PlaceholderMapPreview implements MapPreview {
  const PlaceholderMapPreview();

  @override
  Widget buildPreview({
    required double lat,
    required double lng,
    required void Function(double lat, double lng) onCenterChanged,
    MapController? mapController,
  }) {
    return GestureDetector(
      key: const ValueKey('placeholder_map_preview'),
      behavior: HitTestBehavior.opaque,
      onPanUpdate: (details) {
        final nextLat =
            (lat + (details.delta.dy * 0.0001)).clamp(-85.0, 85.0);
        final nextLng =
            (lng - (details.delta.dx * 0.0001)).clamp(-180.0, 180.0);
        onCenterChanged(nextLat, nextLng);
      },
      child: SizedBox.expand(
        child: CustomPaint(
          painter: _PlaceholderGridPainter(lat: lat, lng: lng),
        ),
      ),
    );
  }

  @override
  void moveTo({
    required double lat,
    required double lng,
    MapController? mapController,
  }) {

  }
}

final class FlutterMapPreview implements MapPreview {
  const FlutterMapPreview(this.tileStrategy);

  final MapTileStrategy tileStrategy;

  @override
  Widget buildPreview({
    required double lat,
    required double lng,
    required void Function(double lat, double lng) onCenterChanged,
    MapController? mapController,
  }) {
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        initialCenter: LatLng(lat, lng),
        initialZoom: 15,
        onPositionChanged: (camera, hasGesture) {
          if (hasGesture) {
            onCenterChanged(camera.center.latitude, camera.center.longitude);
          }
        },
      ),
      children: [
        tileStrategy.buildLayer(),
      ],
    );
  }

  @override
  void moveTo({
    required double lat,
    required double lng,
    MapController? mapController,
  }) {
    mapController?.move(LatLng(lat, lng), 16);
  }
}

final mapPreviewProvider = Provider<MapPreview>((ref) {
  final env = ref.watch(appEnvProvider);
  final online = ref.watch(isOnlineProvider);
  if (env.isProto || !online) {
    return const PlaceholderMapPreview();
  }
  return FlutterMapPreview(ref.watch(mapTileStrategyProvider));
});

class _PlaceholderGridPainter extends CustomPainter {
  const _PlaceholderGridPainter({
    required this.lat,
    required this.lng,
  });

  final double lat;
  final double lng;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFE8ECEF);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final gridPaint = Paint()
      ..color = const Color(0xFFD5DCE3)
      ..strokeWidth = 1;

    const step = 48.0;
    final offsetX = (lng * 1000) % step;
    final offsetY = (lat * 1000) % step;

    for (var x = offsetX; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = offsetY; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(0, size.height * 0.38),
      Offset(size.width, size.height * 0.38),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.42, 0),
      Offset(size.width * 0.42, size.height),
      roadPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PlaceholderGridPainter oldDelegate) =>
      oldDelegate.lat != lat || oldDelegate.lng != lng;
}
