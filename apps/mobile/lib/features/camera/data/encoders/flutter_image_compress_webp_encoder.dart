import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:mobile/features/camera/domain/services/evidence_capture_facade.dart';

class FlutterImageCompressWebpEncoder implements WebpImageEncoder {
  const FlutterImageCompressWebpEncoder();

  @override
  Future<EncodedWebpImage> encode({
    required Uint8List inputBytes,
    required int maxLongEdge,
    required int quality,
  }) async {
    final sourceSize = await _decodeDimensions(inputBytes);
    final target = _fitLongEdge(
      width: sourceSize.$1,
      height: sourceSize.$2,
      maxLongEdge: maxLongEdge,
    );

    final encoded = await FlutterImageCompress.compressWithList(
      inputBytes,
      minWidth: target.$1,
      minHeight: target.$2,
      quality: quality,
      format: CompressFormat.webp,
    );

    final outputSize = await _decodeDimensions(encoded);
    return EncodedWebpImage(
      bytes: encoded,
      width: outputSize.$1 > 0 ? outputSize.$1 : target.$1,
      height: outputSize.$2 > 0 ? outputSize.$2 : target.$2,
    );
  }

  static Future<(int, int)> _decodeDimensions(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final w = frame.image.width;
      final h = frame.image.height;
      frame.image.dispose();
      codec.dispose();
      return (w, h);
    } catch (_) {
      return (0, 0);
    }
  }

  static (int, int) _fitLongEdge({
    required int width,
    required int height,
    required int maxLongEdge,
  }) {
    if (width <= 0 || height <= 0) {
      return (maxLongEdge, maxLongEdge);
    }
    final longEdge = math.max(width, height);
    if (longEdge <= maxLongEdge) {
      return (width, height);
    }
    final scale = maxLongEdge / longEdge;
    return (
      math.max(1, (width * scale).round()),
      math.max(1, (height * scale).round()),
    );
  }
}
