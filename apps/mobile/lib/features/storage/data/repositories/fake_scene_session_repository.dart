import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/core/utils/uuid.dart';
import 'package:mobile/features/storage/domain/entities/scene_session.dart';
import 'package:mobile/features/storage/domain/repositories/scene_session_repository.dart';

final class FakeSceneSessionRepository implements SceneSessionRepository {
  FakeSceneSessionRepository({Clock clock = const SystemClock()})
      : _clock = clock;

  final Clock _clock;
  final Map<String, SceneSession> _sessions = {};

  @override
  Future<Result<SceneSession>> createSession({
    required String ownerUid,
    double? lat,
    double? lng,
    double? accuracyM,
  }) async {
    final session = SceneSession(
      id: 'scene_${generateUuidV4().substring(0, 8)}',
      ownerUid: ownerUid,
      createdAt: _clock.now(),
      lat: lat,
      lng: lng,
      accuracyM: accuracyM,
    );
    _sessions[session.id] = session;
    return Ok(session);
  }

  @override
  Future<Result<SceneSession>> getSessionById(String id) async {
    final found = _sessions[id];
    if (found == null) return const Err(NotFoundFailure());
    return Ok(found);
  }

  @override
  Future<Result<void>> markAttached(String id) async {
    final found = _sessions[id];
    if (found != null) {
      _sessions[id] = found.copyWith(status: SceneSessionStatus.attached);
    }
    return const Ok(null);
  }
}
