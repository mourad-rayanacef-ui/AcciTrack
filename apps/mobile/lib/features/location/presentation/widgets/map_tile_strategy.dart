import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';

abstract interface class MapTileStrategy {
  Widget buildLayer();
}

final class OsmNetworkTileStrategy implements MapTileStrategy {
  const OsmNetworkTileStrategy({this.customTemplate = AppEnv.tileUrl});

  final String customTemplate;

  static const String defaultTemplate =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  String get effectiveUrlTemplate => customTemplate.trim().isNotEmpty
      ? customTemplate.trim()
      : defaultTemplate;

  @override
  Widget buildLayer() {
    return TileLayer(
      urlTemplate: effectiveUrlTemplate,
      userAgentPackageName: 'com.accitrack.mobile',
    );
  }
}

final class OfflineFallbackTileStrategy implements MapTileStrategy {
  const OfflineFallbackTileStrategy();

  @override
  Widget buildLayer() {
    return const SizedBox.expand(
      child: CustomPaint(
        painter: _OfflineGridPainter(),
      ),
    );
  }
}

final mapTileStrategyProvider = Provider<MapTileStrategy>((ref) {
  final env = ref.watch(appEnvProvider);
  final online = ref.watch(isOnlineProvider);
  if (env.isProto || !online) {
    return const OfflineFallbackTileStrategy();
  }
  return const OsmNetworkTileStrategy();
});

class _OfflineGridPainter extends CustomPainter {
  const _OfflineGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFE8ECEF);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final gridPaint = Paint()
      ..color = const Color(0xFFD5DCE3)
      ..strokeWidth = 1;

    const step = 48.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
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
  bool shouldRepaint(covariant _OfflineGridPainter oldDelegate) => false;
}
