import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/location/domain/repositories/geocoding_repository.dart';

final class FakeGeocodingRepository implements GeocodingRepository {
  const FakeGeocodingRepository();

  @override
  Future<Result<String>> reverseGeocode({
    required double lat,
    required double lng,
    String? locale,
  }) async {
    if ((lat - 36.7538).abs() <= 0.03 && (lng - 3.0588).abs() <= 0.03) {
      return const Ok('Rue Didouche Mourad, Algiers Centre');
    }
    if ((lat - 36.7167).abs() <= 0.05 && (lng - 3.1833).abs() <= 0.05) {
      return const Ok('Bab Ezzouar, Algiers');
    }
    return Ok('Algeria (${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)})');
  }
}
