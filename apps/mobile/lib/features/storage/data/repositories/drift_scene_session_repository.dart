import 'package:drift/drift.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/core/utils/uuid.dart';
import 'package:mobile/features/storage/domain/entities/scene_session.dart';
import 'package:mobile/features/storage/domain/repositories/scene_session_repository.dart';

final class DriftSceneSessionRepository implements SceneSessionRepository {
  DriftSceneSessionRepository({
    required AppDatabase db,
    Clock clock = const SystemClock(),
  })  : _db = db,
        _clock = clock;

  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<Result<SceneSession>> createSession({
    required String ownerUid,
    double? lat,
    double? lng,
    double? accuracyM,
  }) async {
    try {
      final now = _clock.now();
      final nowSec = now.millisecondsSinceEpoch ~/ 1000;
      final id = generateUuidV4();
      await _db.into(_db.sceneSessionTable).insert(
            SceneSessionTableCompanion.insert(
              id: id,
              ownerUid: ownerUid,
              createdAt: nowSec,
              lat: Value(lat),
              lng: Value(lng),
              accuracyM: Value(accuracyM),
              status: const Value('open'),
            ),
          );
      return Ok(
        SceneSession(
          id: id,
          ownerUid: ownerUid,
          createdAt: DateTime.fromMillisecondsSinceEpoch(nowSec * 1000),
          lat: lat,
          lng: lng,
          accuracyM: accuracyM,
        ),
      );
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<SceneSession>> getSessionById(String id) async {
    try {
      final row = await (_db.select(_db.sceneSessionTable)
            ..where((t) => t.id.equals(id))
            ..limit(1))
          .getSingleOrNull();
      if (row == null) return const Err(NotFoundFailure());
      return Ok(
        SceneSession(
          id: row.id,
          ownerUid: row.ownerUid,
          createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt * 1000),
          lat: row.lat,
          lng: row.lng,
          accuracyM: row.accuracyM,
          status: switch (row.status) {
            'attached' => SceneSessionStatus.attached,
            'discarded' => SceneSessionStatus.discarded,
            _ => SceneSessionStatus.open,
          },
        ),
      );
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<void>> markAttached(String id) async {
    try {
      await (_db.update(_db.sceneSessionTable)..where((t) => t.id.equals(id)))
          .write(const SceneSessionTableCompanion(status: Value('attached')));
      return const Ok(null);
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }
}
