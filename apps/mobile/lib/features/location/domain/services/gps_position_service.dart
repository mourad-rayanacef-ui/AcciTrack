import 'package:equatable/equatable.dart';
import 'package:mobile/core/result/result.dart';

final class GpsPositionFix extends Equatable {
  const GpsPositionFix({
    required this.lat,
    required this.lng,
    required this.accuracyM,
  });

  final double lat;
  final double lng;
  final double accuracyM;

  @override
  List<Object?> get props => [lat, lng, accuracyM];
}

abstract interface class GpsPositionService {
  Future<Result<GpsPositionFix>> getCurrentPosition();
}
