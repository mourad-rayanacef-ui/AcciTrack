import 'package:equatable/equatable.dart';

final class PickedLocation extends Equatable {
  const PickedLocation({
    required this.lat,
    required this.lng,
    this.address,
    this.accuracyM,
    this.isOfflineFallback = false,
  });

  final double lat;
  final double lng;
  final String? address;
  final double? accuracyM;
  final bool isOfflineFallback;

  String get formattedCoordinates =>
      '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';

  String get displayAddress {
    final trimmed = address?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    return formattedCoordinates;
  }

  Map<String, dynamic> toPayload() => {
        'lat': lat,
        'lng': lng,
        'address': displayAddress,
        if (accuracyM != null) 'accuracyM': accuracyM,
      };

  @override
  List<Object?> get props => [lat, lng, address, accuracyM, isOfflineFallback];
}
