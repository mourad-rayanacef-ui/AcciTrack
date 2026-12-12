import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';

final class FakeCommandTransport implements CommandTransport {
  FakeCommandTransport({Clock clock = const SystemClock()}) : _clock = clock;

  final Clock _clock;
  int _counter = 0;
  final Map<String, SubmittedClaimReceipt> _byIdempotencyKey = {};

  @override
  Future<Result<String>> uploadEvidence({
    required String evidenceId,
    required String uid,
  }) async {
    return Ok('staging/$uid/$evidenceId.webp');
  }

  @override
  Future<Result<SubmittedClaimReceipt>> submitClaim({
    required Map<String, dynamic> payload,
    required String idempotencyKey,
  }) async {
    final existing = _byIdempotencyKey[idempotencyKey];
    if (existing != null) {
      return Ok(existing);
    }
    _counter += 1;
    final now = _clock.now().toUtc();
    final seq = _counter.toString().padLeft(6, '0');
    final receipt = SubmittedClaimReceipt(
      claimId: 'clm_fake_$_counter',
      claimNumber: 'ACC-${now.year}-$seq',
      status: 'submitted',
      submittedAtIso: now.toIso8601String(),
      deadlineDays: 7,
      deadlineAtIso: now.add(const Duration(days: 7)).toIso8601String(),
    );
    _byIdempotencyKey[idempotencyKey] = receipt;
    return Ok(receipt);
  }

  @override
  Future<Result<void>> attachEvidence({
    required String claimId,
    required String uid,
    required List<String> evidenceIds,
    required String slotKey,
    required String category,
    required String idempotencyKey,
    String? notes,
  }) async {
    return const Ok(null);
  }
}
