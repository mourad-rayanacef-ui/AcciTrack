import 'package:mobile/core/result/result.dart';

abstract interface class EvidenceRetentionService {
  Future<Result<int>> purgeExpired();
}

final class NoopEvidenceRetentionService implements EvidenceRetentionService {
  const NoopEvidenceRetentionService();

  @override
  Future<Result<int>> purgeExpired() async => const Ok(0);
}
