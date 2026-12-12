import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/location/domain/services/gps_position_service.dart';

final class GeolocatorGpsService implements GpsPositionService {
  const GeolocatorGpsService();

  @override
  Future<Result<GpsPositionFix>> getCurrentPosition() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        return const Err(
          LocationUnavailableFailure(cause: 'Location service disabled'),
        );
      }

      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return const Err(
          PermissionFailure(cause: 'Location permission denied'),
        );
      }

      try {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
          ),
        ).timeout(const Duration(seconds: 6));
        return Ok(
          GpsPositionFix(
            lat: pos.latitude,
            lng: pos.longitude,
            accuracyM: pos.accuracy,
          ),
        );
      } on TimeoutException {
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) {
          return Ok(
            GpsPositionFix(
              lat: last.latitude,
              lng: last.longitude,
              accuracyM: last.accuracy,
            ),
          );
        }
        return const Err(LocationUnavailableFailure(cause: 'GPS timed out'));
      }
    } catch (e) {
      return Err(LocationUnavailableFailure(cause: e));
    }
  }
}
