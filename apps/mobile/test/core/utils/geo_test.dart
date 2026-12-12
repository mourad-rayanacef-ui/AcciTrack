import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/utils/geo.dart';

void main() {
  group('GeoUtils.haversineDistanceMeters', () {
    test('returns 0 for identical coordinates', () {
      final d = GeoUtils.haversineDistanceMeters(
        lat1: 36.7538,
        lng1: 3.0588,
        lat2: 36.7538,
        lng2: 3.0588,
      );
      expect(d, closeTo(0, 0.01));
    });

    test('computes short distance accurately (~40m)', () {
      final d = GeoUtils.haversineDistanceMeters(
        lat1: 36.7538,
        lng1: 3.0588,
        lat2: 36.7541,
        lng2: 3.0590,
      );
      expect(d, inInclusiveRange(35.0, 42.0));
    });
  });
}
