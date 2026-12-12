import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';

final class EncodedWebpImage extends Equatable {
  const EncodedWebpImage({
    required this.bytes,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final int width;
  final int height;

  @override
  List<Object?> get props => [bytes, width, height];
}

abstract interface class WebpImageEncoder {
  Future<EncodedWebpImage> encode({
    required Uint8List inputBytes,
    required int maxLongEdge,
    required int quality,
  });
}

abstract interface class EvidenceCaptureFacade {
  Future<Result<EvidenceItem>> captureAndStore({
    required String ownerUid,
    required EvidenceType type,
    String? vehicleId,
    String? sceneId,
  });
}
