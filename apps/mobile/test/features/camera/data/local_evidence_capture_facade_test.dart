import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/camera/data/services/local_evidence_capture_facade.dart';
import 'package:mobile/features/camera/domain/services/camera_source.dart';
import 'package:mobile/features/camera/domain/services/evidence_capture_facade.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:path/path.dart' as p;

class _FakePipelineCameraSource implements CameraSource {
  _FakePipelineCameraSource({
    required this.rawBytes,
    this.tempFile,
    this.gpsFix,
    this.gpsDelay = Duration.zero,
    this.gpsThrows = false,
  });

  final Uint8List rawBytes;
  final File? tempFile;
  final GpsFix? gpsFix;
  final Duration gpsDelay;
  final bool gpsThrows;

  @override
  bool get isInitialized => true;

  @override
  Object? get previewHandle => null;

  @override
  Future<CameraPermissionState> checkPermission() async =>
      CameraPermissionState.granted;

  @override
  Future<CameraPermissionState> requestPermission() async =>
      CameraPermissionState.granted;

  @override
  Future<bool> openSettings() async => true;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> setFlash({required bool enabled}) async {}

  @override
  Future<CapturedRawPhoto> capturePhoto() async {
    return CapturedRawPhoto(
      bytes: rawBytes,
      tempFilePath: tempFile?.path,
      width: 3200,
      height: 2400,
    );
  }

  @override
  Future<GpsFix?> getCurrentGps({
    Duration timeout = const Duration(seconds: 4),
  }) async {
    if (gpsDelay > Duration.zero) {
      await Future<void>.delayed(gpsDelay);
    }
    if (gpsThrows) {
      throw Exception('GPS hardware error');
    }
    return gpsFix;
  }

  @override
  Future<void> dispose() async {}
}

class _DeterministicWebpEncoder implements WebpImageEncoder {
  final List<int> requestedLongEdges = [];
  final List<int> requestedQualities = [];

  @override
  Future<EncodedWebpImage> encode({
    required Uint8List inputBytes,
    required int maxLongEdge,
    required int quality,
  }) async {
    requestedLongEdges.add(maxLongEdge);
    requestedQualities.add(quality);

    // Build deterministic synthetic WebP-like payload sized appropriately
    // (< 2 MB for main image, < 30 KB for thumbnail).
    final isThumb = maxLongEdge <= 320;
    final length = isThumb ? 4096 : 120000;
    final digest = sha256.convert(inputBytes).bytes;
    final out = Uint8List(length);
    for (var i = 0; i < length; i++) {
      out[i] = (digest[i % digest.length] + quality + (maxLongEdge & 0xff)) %
          256;
    }
    final width = maxLongEdge;
    final height = (maxLongEdge * 3) ~/ 4;
    return EncodedWebpImage(bytes: out, width: width, height: height);
  }
}

void main() {
  late Directory tempDocsDir;
  late AppDatabase db;
  late TestClock clock;

  setUp(() async {
    tempDocsDir = await Directory.systemTemp.createTemp('accitrack_pipe_');
    db = AppDatabase(NativeDatabase.memory());
    clock = TestClock(DateTime(2026, 6, 12, 14, 32));
  });

  tearDown(() async {
    await db.close();
    if (tempDocsDir.existsSync()) {
      await tempDocsDir.delete(recursive: true);
    }
  });

  test('same input bytes give identical sha256 hashes, valid sizes, stamp, '
      'and delete original JPEG', () async {
    final originalJpeg = File(p.join(tempDocsDir.path, 'raw_cam.jpg'));
    final rawBytes = Uint8List.fromList(
      List<int>.generate(2048, (i) => i % 251),
    );
    await originalJpeg.writeAsBytes(rawBytes);

    final encoder = _DeterministicWebpEncoder();
    var counter = 0;
    final facade1 = LocalEvidenceCaptureFacade(
      cameraSource: _FakePipelineCameraSource(
        rawBytes: rawBytes,
        tempFile: originalJpeg,
        gpsFix: const GpsFix(lat: 36.7538, lng: 3.0588, accuracyM: 5.5),
      ),
      db: db,
      clock: clock,
      encoder: encoder,
      documentsDirProvider: () async => tempDocsDir,
      idGenerator: () => 'id_${++counter}',
    );

    final res1 = await facade1.captureAndStore(
      ownerUid: 'usr_1',
      type: EvidenceType.plate,
    );
    expect(res1, isA<Ok<EvidenceItem>>());
    final item1 = (res1 as Ok<EvidenceItem>).value;

    // Original JPEG must be deleted.
    expect(originalJpeg.existsSync(), isFalse);

    // Files exist at evidence/<id>.webp and evidence/<id>_thumb.webp.
    final webpFile = File(item1.webpPath);
    final thumbFile = File(item1.thumbPath);
    expect(webpFile.existsSync(), isTrue);
    expect(thumbFile.existsSync(), isTrue);
    expect(
      item1.webpPath.endsWith(p.join('evidence', 'id_1.webp')),
      isTrue,
    );
    expect(
      item1.thumbPath.endsWith(p.join('evidence', 'id_1_thumb.webp')),
      isTrue,
    );

    // Size budgets: WebP < 2 MB, thumb < 30 KB.
    expect(webpFile.lengthSync(), lessThan(2 * 1024 * 1024));
    expect(thumbFile.lengthSync(), lessThan(30 * 1024));

    // Encoding settings: 1600 px q80 + 320 px q70.
    expect(encoder.requestedLongEdges, [1600, 320]);
    expect(encoder.requestedQualities, [80, 70]);

    // Stamp present and matches injected Clock & GPS.
    expect(item1.capturedAt, DateTime(2026, 6, 12, 14, 32));
    expect(item1.lat, 36.7538);
    expect(item1.lng, 3.0588);
    expect(item1.accuracyM, 5.5);
    expect(item1.uploadState, EvidenceUploadState.local);

    // Row inserted in Drift with upload_state = 'local'.
    final rows = await db.select(db.evidenceTable).get();
    expect(rows.length, 1);
    expect(rows.first.uploadState, 'local');
    expect(rows.first.sha256Original, item1.sha256Original);
    expect(rows.first.sha256Webp, item1.sha256Webp);

    // Second run with identical input yields identical hashes.
    final res2 = await facade1.captureAndStore(
      ownerUid: 'usr_1',
      type: EvidenceType.plate,
    );
    final item2 = (res2 as Ok<EvidenceItem>).value;
    expect(item2.sha256Original, item1.sha256Original);
    expect(item2.sha256Webp, item1.sha256Webp);
  });

  test('uses 2000 px max edge for document mode', () async {
    final encoder = _DeterministicWebpEncoder();
    final facade = LocalEvidenceCaptureFacade(
      cameraSource: _FakePipelineCameraSource(
        rawBytes: Uint8List.fromList([1, 2, 3, 4]),
      ),
      db: db,
      clock: clock,
      encoder: encoder,
      documentsDirProvider: () async => tempDocsDir,
      idGenerator: () => 'doc_1',
    );

    final res = await facade.captureAndStore(
      ownerUid: 'usr_1',
      type: EvidenceType.document,
    );
    expect(res, isA<Ok<EvidenceItem>>());
    expect(encoder.requestedLongEdges, [2000, 320]);
    expect(encoder.requestedQualities, [80, 70]);
  });

  test('stores null GPS and continues if GPS throws', () async {
    final facade = LocalEvidenceCaptureFacade(
      cameraSource: _FakePipelineCameraSource(
        rawBytes: Uint8List.fromList([5, 6, 7, 8]),
        gpsThrows: true,
      ),
      db: db,
      clock: clock,
      encoder: _DeterministicWebpEncoder(),
      documentsDirProvider: () async => tempDocsDir,
      idGenerator: () => 'no_gps_1',
    );

    final res = await facade.captureAndStore(
      ownerUid: 'usr_1',
      type: EvidenceType.scene,
    );
    expect(res, isA<Ok<EvidenceItem>>());
    final item = (res as Ok<EvidenceItem>).value;
    expect(item.lat, isNull);
    expect(item.lng, isNull);
    expect(item.accuracyM, isNull);
  });

  test('stores null GPS when GPS times out', () async {
    final facade = LocalEvidenceCaptureFacade(
      cameraSource: _FakePipelineCameraSource(
        rawBytes: Uint8List.fromList([5, 6, 7, 8]),
        gpsFix: const GpsFix(lat: 36.7, lng: 3, accuracyM: 5),
        gpsDelay: const Duration(milliseconds: 120),
      ),
      db: db,
      clock: clock,
      encoder: _DeterministicWebpEncoder(),
      documentsDirProvider: () async => tempDocsDir,
      idGenerator: () => 'timeout_gps_1',
      gpsTimeout: const Duration(milliseconds: 20),
    );

    final res = await facade.captureAndStore(
      ownerUid: 'usr_1',
      type: EvidenceType.scene,
    );
    expect(res, isA<Ok<EvidenceItem>>());
    final item = (res as Ok<EvidenceItem>).value;
    expect(item.lat, isNull);
    expect(item.lng, isNull);
    expect(item.accuracyM, isNull);
  });

  test('deletes written WebP and thumbnail files if DB insert fails',
      () async {
    final rawJpeg = File(p.join(tempDocsDir.path, 'raw_fail.jpg'));
    await rawJpeg.writeAsBytes(Uint8List.fromList([9, 8, 7, 6]));

    final facade = LocalEvidenceCaptureFacade(
      cameraSource: _FakePipelineCameraSource(
        rawBytes: Uint8List.fromList([9, 8, 7, 6]),
        tempFile: rawJpeg,
      ),
      db: db,
      clock: clock,
      encoder: _DeterministicWebpEncoder(),
      documentsDirProvider: () async => tempDocsDir,
      idGenerator: () => 'rollback_1',
    );

    // Passing a non-existent vehicleId triggers foreign key SqliteException.
    final res = await facade.captureAndStore(
      ownerUid: 'usr_1',
      type: EvidenceType.scene,
      vehicleId: 'non_existent_vehicle',
    );

    expect(res, isA<Err<EvidenceItem>>());
    expect(
      File(p.join(tempDocsDir.path, 'evidence', 'rollback_1.webp'))
          .existsSync(),
      isFalse,
    );
    expect(
      File(p.join(tempDocsDir.path, 'evidence', 'rollback_1_thumb.webp'))
          .existsSync(),
      isFalse,
    );
    // Original JPEG must still be deleted.
    expect(rawJpeg.existsSync(), isFalse);
  });
}
