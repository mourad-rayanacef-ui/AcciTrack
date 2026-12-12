import 'package:equatable/equatable.dart';

enum SceneSessionStatus {
  open,
  attached,
  discarded,
}

final class SceneSession extends Equatable {
  const SceneSession({
    required this.id,
    required this.ownerUid,
    required this.createdAt,
    this.lat,
    this.lng,
    this.accuracyM,
    this.status = SceneSessionStatus.open,
  });

  final String id;
  final String ownerUid;
  final DateTime createdAt;
  final double? lat;
  final double? lng;
  final double? accuracyM;
  final SceneSessionStatus status;

  SceneSession copyWith({
    SceneSessionStatus? status,
  }) {
    return SceneSession(
      id: id,
      ownerUid: ownerUid,
      createdAt: createdAt,
      lat: lat,
      lng: lng,
      accuracyM: accuracyM,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
        id,
        ownerUid,
        createdAt,
        lat,
        lng,
        accuracyM,
        status,
      ];
}
