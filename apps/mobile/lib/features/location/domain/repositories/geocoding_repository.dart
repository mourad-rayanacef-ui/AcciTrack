import 'package:mobile/core/result/result.dart';

abstract interface class GeocodingRepository {
  Future<Result<String>> reverseGeocode({
    required double lat,
    required double lng,
    String? locale,
  });
}
