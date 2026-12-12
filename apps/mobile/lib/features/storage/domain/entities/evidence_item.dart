import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:mobile/core/prototype/prototype.dart';

enum EvidenceType {
  scene('scene'),
  plate('plate'),
  damage('damage'),
  constat('constat'),
  otherParty('other_party'),
  document('document'),
  other('other');

  const EvidenceType(this.value);
  final String value;

  static EvidenceType fromValue(String value) {
    return EvidenceType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => EvidenceType.other,
    );
  }
}

enum EvidenceUploadState {
  local,
  uploading,
  uploaded,
  failed,
}

final class EvidenceItem extends Equatable implements Prototype<EvidenceItem> {
  const EvidenceItem({
    required this.id,
    required this.ownerUid,
    required this.type,
    required this.webpPath,
    required this.thumbPath,
    required this.sha256Original,
    required this.sha256Webp,
    required this.width,
    required this.height,
    required this.sizeBytes,
    required this.capturedAt,
    required this.createdAt,
    this.vehicleId,
    this.sceneId,
    this.lat,
    this.lng,
    this.accuracyM,
    this.uploadState = EvidenceUploadState.local,
    this.imageBytes,
  });

  final String id;
  final String ownerUid;
  final String? vehicleId;
  final String? sceneId;
  final EvidenceType type;
  final String webpPath;
  final String thumbPath;
  final String sha256Original;
  final String sha256Webp;
  final int width;
  final int height;
  final int sizeBytes;
  final DateTime capturedAt;
  final double? lat;
  final double? lng;
  final double? accuracyM;
  final EvidenceUploadState uploadState;
  final DateTime createdAt;
  final Uint8List? imageBytes;

  int get daysRemaining {
    final expiryDate = capturedAt.add(const Duration(days: 30));
    final diff = expiryDate.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }

  @override
  EvidenceItem clone() => EvidenceItem(
        id: id,
        ownerUid: ownerUid,
        type: type,
        webpPath: webpPath,
        thumbPath: thumbPath,
        sha256Original: sha256Original,
        sha256Webp: sha256Webp,
        width: width,
        height: height,
        sizeBytes: sizeBytes,
        capturedAt: capturedAt,
        createdAt: createdAt,
        vehicleId: vehicleId,
        sceneId: sceneId,
        lat: lat,
        lng: lng,
        accuracyM: accuracyM,
        uploadState: uploadState,
        imageBytes: imageBytes != null ? Uint8List.fromList(imageBytes!) : null,
      );

  EvidenceItem copyWith({
    String? id,
    String? ownerUid,
    String? vehicleId,
    String? sceneId,
    EvidenceType? type,
    String? webpPath,
    String? thumbPath,
    String? sha256Original,
    String? sha256Webp,
    int? width,
    int? height,
    int? sizeBytes,
    DateTime? capturedAt,
    double? lat,
    double? lng,
    double? accuracyM,
    EvidenceUploadState? uploadState,
    DateTime? createdAt,
    Uint8List? imageBytes,
  }) {
    return EvidenceItem(
      id: id ?? this.id,
      ownerUid: ownerUid ?? this.ownerUid,
      type: type ?? this.type,
      webpPath: webpPath ?? this.webpPath,
      thumbPath: thumbPath ?? this.thumbPath,
      sha256Original: sha256Original ?? this.sha256Original,
      sha256Webp: sha256Webp ?? this.sha256Webp,
      width: width ?? this.width,
      height: height ?? this.height,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      capturedAt: capturedAt ?? this.capturedAt,
      createdAt: createdAt ?? this.createdAt,
      vehicleId: vehicleId ?? this.vehicleId,
      sceneId: sceneId ?? this.sceneId,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      accuracyM: accuracyM ?? this.accuracyM,
      uploadState: uploadState ?? this.uploadState,
      imageBytes: imageBytes ?? this.imageBytes,
    );
  }

  @override
  List<Object?> get props => [
        id,
        ownerUid,
        vehicleId,
        sceneId,
        type,
        webpPath,
        thumbPath,
        sha256Original,
        sha256Webp,
        width,
        height,
        sizeBytes,
        capturedAt,
        lat,
        lng,
        accuracyM,
        uploadState,
        createdAt,
      ];
}
