import 'dart:io';
import 'dart:typed_data';

abstract final class PlaceholderImageGenerator {
  static Uint8List createSolidPng({
    int width = 100,
    int height = 100,
    int red = 29,
    int green = 78,
    int blue = 216,
    int alpha = 255,
  }) {

    final rawScanlines = BytesBuilder();
    for (var y = 0; y < height; y++) {
      rawScanlines.addByte(0);
      for (var x = 0; x < width; x++) {

        final r = (red + (x % 20)) % 256;
        final g = (green + (y % 20)) % 256;
        final b = blue % 256;
        rawScanlines
          ..addByte(r)
          ..addByte(g)
          ..addByte(b)
          ..addByte(alpha);
      }
    }

    final compressed = zlib.encode(rawScanlines.toBytes());

    final builder = BytesBuilder()

      ..add([137, 80, 78, 71, 13, 10, 26, 10]);

    final ihdrData = BytesBuilder();
    ihdrData
      ..add(_int32(width))
      ..add(_int32(height))
      ..addByte(8)
      ..addByte(6)
      ..addByte(0)
      ..addByte(0)
      ..addByte(0);

    _writeChunk(builder, 'IHDR', ihdrData.toBytes());

    _writeChunk(builder, 'IDAT', compressed);

    _writeChunk(builder, 'IEND', Uint8List(0));

    return builder.toBytes();
  }

  static List<int> _int32(int val) {
    return [
      (val >> 24) & 0xFF,
      (val >> 16) & 0xFF,
      (val >> 8) & 0xFF,
      val & 0xFF,
    ];
  }

  static void _writeChunk(BytesBuilder builder, String type, List<int> data) {
    final typeBytes = type.codeUnits;
    final length = data.length;
    builder.add(_int32(length));
    builder.add(typeBytes);
    builder.add(data);

    final crcData = <int>[...typeBytes, ...data];
    final crc = _crc32(crcData);
    builder.add(_int32(crc));
  }

  static int _crc32(List<int> bytes) {
    var crc = 0xFFFFFFFF;
    for (final byte in bytes) {
      crc = _crcTable[(crc ^ byte) & 0xFF] ^ (crc >>> 8);
    }
    return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
  }

  static final List<int> _crcTable = () {
    final table = List<int>.filled(256, 0);
    for (var n = 0; n < 256; n++) {
      var c = n;
      for (var k = 0; k < 8; k++) {
        if ((c & 1) != 0) {
          c = 0xEDB88320 ^ (c >>> 1);
        } else {
          c = c >>> 1;
        }
      }
      table[n] = c;
    }
    return table;
  }();
}
