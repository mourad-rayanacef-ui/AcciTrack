import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/storage/domain/entities/scene_session.dart';

abstract interface class SceneSessionRepository {
  Future<Result<SceneSession>> createSession({
    required String ownerUid,
    double? lat,
    double? lng,
    double? accuracyM,
  });

  Future<Result<SceneSession>> getSessionById(String id);

  Future<Result<void>> markAttached(String id);
}
