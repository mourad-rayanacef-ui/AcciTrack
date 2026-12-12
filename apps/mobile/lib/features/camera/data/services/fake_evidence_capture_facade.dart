import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/core/utils/uuid.dart';
import 'package:mobile/features/camera/domain/services/camera_source.dart';
import 'package:mobile/features/camera/domain/services/evidence_capture_facade.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/domain/repositories/storage_repository.dart';

typedef IdGenerator = String Function();

class FakeEvidenceCaptureFacade implements EvidenceCaptureFacade {
  FakeEvidenceCaptureFacade({
    required CameraSource cameraSource,
    required StorageRepository storageRepository,
    required Clock clock,
    IdGenerator idGenerator = generateUuidV4,
  })  : _cameraSource = cameraSource,
        _storageRepository = storageRepository,
        _clock = clock,
        _idGenerator = idGenerator;

  final CameraSource _cameraSource;
  final StorageRepository _storageRepository;
  final Clock _clock;
  final IdGenerator _idGenerator;

  @override
  Future<Result<EvidenceItem>> captureAndStore({
    required String ownerUid,
    required EvidenceType type,
    String? vehicleId,
    String? sceneId,
  }) async {
    final raw = await _cameraSource.capturePhoto();
    if (raw.tempFilePath != null) {
      final f = File(raw.tempFilePath!);
      if (f.existsSync()) {
        await f.delete();
      }
    }
    final now = _clock.now();
    final gps = await _cameraSource.getCurrentGps();
    final hash = sha256.convert(raw.bytes).toString();
    final id = 'evi_${_idGenerator().substring(0, 8)}';

    final item = EvidenceItem(
      id: id,
      ownerUid: ownerUid,
      vehicleId: vehicleId,
      sceneId: sceneId,
      type: type,
      webpPath: 'storage/$id.webp',
      thumbPath: 'storage/${id}_thumb.webp',
      sha256Original: hash,
      sha256Webp: hash,
      width: raw.width ?? 1600,
      height: raw.height ?? 1200,
      sizeBytes: raw.bytes.length,
      capturedAt: now,
      lat: gps?.lat,
      lng: gps?.lng,
      accuracyM: gps?.accuracyM,
      createdAt: now,
      imageBytes: raw.bytes,
    );

    return _storageRepository.addEvidenceItem(item);
  }
}
