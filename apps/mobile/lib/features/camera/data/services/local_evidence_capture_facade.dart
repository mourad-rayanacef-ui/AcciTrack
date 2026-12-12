import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/core/utils/uuid.dart';
import 'package:mobile/features/camera/data/encoders/flutter_image_compress_webp_encoder.dart';
import 'package:mobile/features/camera/domain/services/camera_source.dart';
import 'package:mobile/features/camera/domain/services/evidence_capture_facade.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

typedef DocumentsDirectoryProvider = Future<Directory> Function();
typedef IdGenerator = String Function();

class LocalEvidenceCaptureFacade implements EvidenceCaptureFacade {
  LocalEvidenceCaptureFacade({
    required CameraSource cameraSource,
    required AppDatabase db,
    required Clock clock,
    WebpImageEncoder encoder = const FlutterImageCompressWebpEncoder(),
    DocumentsDirectoryProvider? documentsDirProvider,
    IdGenerator idGenerator = generateUuidV4,
    Duration gpsTimeout = const Duration(seconds: 4),
  })  : _cameraSource = cameraSource,
        _db = db,
        _clock = clock,
        _encoder = encoder,
        _documentsDirProvider =
            documentsDirProvider ?? getApplicationDocumentsDirectory,
        _idGenerator = idGenerator,
        _gpsTimeout = gpsTimeout;

  final CameraSource _cameraSource;
  final AppDatabase _db;
  final Clock _clock;
  final WebpImageEncoder _encoder;
  final DocumentsDirectoryProvider _documentsDirProvider;
  final IdGenerator _idGenerator;
  final Duration _gpsTimeout;

  static const int _standardLongEdge = 1600;
  static const int _documentLongEdge = 2000;
  static const int _webpQuality = 80;
  static const int _thumbLongEdge = 320;
  static const int _thumbQuality = 70;

  @override
  Future<Result<EvidenceItem>> captureAndStore({
    required String ownerUid,
    required EvidenceType type,
    String? vehicleId,
    String? sceneId,
  }) async {
    CapturedRawPhoto? raw;
    File? webpFile;
    File? thumbFile;

    try {

      raw = await _cameraSource.capturePhoto();
      final originalBytes = raw.bytes;

      final capturedAt = _clock.now();
      final gpsFuture = _fetchBestEffortGps();

      final sha256OriginalFuture = _sha256Hex(originalBytes);

      final maxEdge = type == EvidenceType.document
          ? _documentLongEdge
          : _standardLongEdge;
      final webp = await _encoder.encode(
        inputBytes: originalBytes,
        maxLongEdge: maxEdge,
        quality: _webpQuality,
      );
      final thumb = await _encoder.encode(
        inputBytes: originalBytes,
        maxLongEdge: _thumbLongEdge,
        quality: _thumbQuality,
      );

      final sha256Original = await sha256OriginalFuture;
      final sha256Webp = await _sha256Hex(webp.bytes);
      final gps = await gpsFuture;

      final id = _idGenerator();
      final docsDir = await _documentsDirProvider();
      final evidenceDir = Directory(p.join(docsDir.path, 'evidence'));
      final webpPath = p.join(evidenceDir.path, '$id.webp');
      final thumbPath = p.join(evidenceDir.path, '${id}_thumb.webp');

      await _writeFilesOffUiThread(
        dirPath: evidenceDir.path,
        webpPath: webpPath,
        webpBytes: webp.bytes,
        thumbPath: thumbPath,
        thumbBytes: thumb.bytes,
      );
      webpFile = File(webpPath);
      thumbFile = File(thumbPath);

      final createdAt = _clock.now();
      final capturedSec = capturedAt.millisecondsSinceEpoch ~/ 1000;
      final createdSec = createdAt.millisecondsSinceEpoch ~/ 1000;

      try {
        await _db.transaction(() async {
          await _db.into(_db.evidenceTable).insert(
                EvidenceTableCompanion.insert(
                  id: id,
                  ownerUid: ownerUid,
                  vehicleId: Value(vehicleId),
                  sceneId: Value(sceneId),
                  type: type.value,
                  webpPath: webpPath,
                  thumbPath: thumbPath,
                  sha256Original: sha256Original,
                  sha256Webp: sha256Webp,
                  width: webp.width,
                  height: webp.height,
                  sizeBytes: webp.bytes.length,
                  capturedAt: capturedSec,
                  lat: Value(gps?.lat),
                  lng: Value(gps?.lng),
                  accuracyM: Value(gps?.accuracyM),
                  uploadState: const Value('local'),
                  createdAt: createdSec,
                ),
              );
        });
      } catch (e) {
        await _deleteFileQuietly(webpFile);
        await _deleteFileQuietly(thumbFile);
        return Err(DatabaseFailure(cause: e));
      }

      return Ok(
        EvidenceItem(
          id: id,
          ownerUid: ownerUid,
          vehicleId: vehicleId,
          sceneId: sceneId,
          type: type,
          webpPath: webpPath,
          thumbPath: thumbPath,
          sha256Original: sha256Original,
          sha256Webp: sha256Webp,
          width: webp.width,
          height: webp.height,
          sizeBytes: webp.bytes.length,
          capturedAt: DateTime.fromMillisecondsSinceEpoch(capturedSec * 1000),
          lat: gps?.lat,
          lng: gps?.lng,
          accuracyM: gps?.accuracyM,
          createdAt: DateTime.fromMillisecondsSinceEpoch(createdSec * 1000),
        ),
      );
    } catch (e) {
      await _deleteFileQuietly(webpFile);
      await _deleteFileQuietly(thumbFile);
      return Err(UnknownFailure(message: e.toString(), cause: e));
    } finally {

      final tempPath = raw?.tempFilePath;
      if (tempPath != null && tempPath.isNotEmpty) {
        await _deleteFileQuietly(File(tempPath));
      }
    }
  }

  Future<GpsFix?> _fetchBestEffortGps() async {
    try {
      return await _cameraSource
          .getCurrentGps(timeout: _gpsTimeout)
          .timeout(_gpsTimeout);
    } catch (_) {
      return null;
    }
  }

  static Future<String> _sha256Hex(Uint8List bytes) {
    return Isolate.run(() => sha256.convert(bytes).toString());
  }

  static Future<void> _writeFilesOffUiThread({
    required String dirPath,
    required String webpPath,
    required Uint8List webpBytes,
    required String thumbPath,
    required Uint8List thumbBytes,
  }) {
    return Isolate.run(() {
      Directory(dirPath).createSync(recursive: true);
      File(webpPath).writeAsBytesSync(webpBytes, flush: true);
      File(thumbPath).writeAsBytesSync(thumbBytes, flush: true);
    });
  }

  static Future<void> _deleteFileQuietly(File? file) async {
    if (file == null) return;
    try {
      if (file.existsSync()) {
        await file.delete();
      }
    } catch (_) {

    }
  }
}
