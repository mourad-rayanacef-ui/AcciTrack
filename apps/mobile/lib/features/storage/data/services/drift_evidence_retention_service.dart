import 'dart:io';

import 'package:drift/drift.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/remote_config/remote_config_service.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/storage/domain/services/evidence_retention_service.dart';

final class DriftEvidenceRetentionService implements EvidenceRetentionService {
  DriftEvidenceRetentionService({
    required AppDatabase db,
    required String ownerUid,
    required RemoteConfigService remoteConfig,
    Clock clock = const SystemClock(),
  })  : _db = db,
        _ownerUid = ownerUid,
        _remoteConfig = remoteConfig,
        _clock = clock;

  static const int fallbackRetentionDays = 30;

  final AppDatabase _db;
  final String _ownerUid;
  final RemoteConfigService _remoteConfig;
  final Clock _clock;

  @override
  Future<Result<int>> purgeExpired() async {
    try {
      final configuredDays = _remoteConfig.storageRetentionDays;
      final retentionDays =
          configuredDays > 0 ? configuredDays : fallbackRetentionDays;
      final cutoffSec = _clock
              .now()
              .subtract(Duration(days: retentionDays))
              .millisecondsSinceEpoch ~/
          1000;

      final query = _db.select(_db.evidenceTable).join([
        leftOuterJoin(
          _db.evidenceLinkTable,
          _db.evidenceLinkTable.evidenceId.equalsExp(_db.evidenceTable.id),
        ),
      ])
        ..where(
          _db.evidenceTable.ownerUid.equals(_ownerUid) &
              _db.evidenceTable.createdAt.isSmallerOrEqualValue(cutoffSec) &
              _db.evidenceLinkTable.id.isNull(),
        );

      final rows = await query.get();
      final expired = [
        for (final row in rows) row.readTable(_db.evidenceTable),
      ];
      if (expired.isEmpty) {
        return const Ok(0);
      }

      final ids = [for (final item in expired) item.id];
      await (_db.delete(_db.evidenceTable)..where((t) => t.id.isIn(ids))).go();

      for (final item in expired) {
        _deleteFileQuietly(item.webpPath);
        _deleteFileQuietly(item.thumbPath);
      }

      return Ok(expired.length);
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  void _deleteFileQuietly(String path) {
    if (path.isEmpty) return;
    try {
      final file = File(path);
      if (file.existsSync()) {
        file.deleteSync();
      }
    } on FileSystemException {
      // Ignore already-deleted or inaccessible local files.
    }
  }
}
