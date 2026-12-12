import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:mobile/core/dedupe/in_flight_deduper.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/location/domain/repositories/geocoding_repository.dart';

final class FirebaseGeocodingRepository implements GeocodingRepository {
  FirebaseGeocodingRepository({
    required FirebaseFunctions functions,
    required InFlightDeduper deduper,
  })  : _functions = functions,
        _deduper = deduper;

  final FirebaseFunctions _functions;
  final InFlightDeduper _deduper;

  @override
  Future<Result<String>> reverseGeocode({
    required double lat,
    required double lng,
    String? locale,
  }) {
    final roundedLat = lat.toStringAsFixed(3);
    final roundedLng = lng.toStringAsFixed(3);
    final key = 'geo:$roundedLat:$roundedLng:${locale ?? 'en'}';

    return _deduper.run(key, () async {
      try {
        final callable = _functions.httpsCallable('reverseGeocode');
        final res = await callable.call<Map<String, dynamic>>({
          'lat': lat,
          'lng': lng,
          if (locale != null && locale.isNotEmpty) 'locale': locale,
        });
        final data = res.data;
        final address = data['address']?.toString().trim();
        if (address != null && address.isNotEmpty) {
          return Ok(address);
        }
        return Ok('${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}');
      } on FirebaseFunctionsException catch (e) {
        return Err(
          NetworkFailure(cause: e.message ?? e.code),
        );
      } catch (e) {
        return Err(NetworkFailure(cause: e));
      }
    });
  }
}
