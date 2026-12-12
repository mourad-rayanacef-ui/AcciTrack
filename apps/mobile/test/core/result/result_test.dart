import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';

void main() {
  group('Result and Failure', () {
    test('Ok handles value, map and flatMap', () {
      const result = Ok<int>(42);

      expect(result.isOk, isTrue);
      expect(result.isErr, isFalse);
      expect(result.valueOrNull, 42);
      expect(result.failureOrNull, isNull);

      final mapped = result.map((v) => v * 2);
      expect(mapped, const Ok<int>(84));

      final flatMapped = result.flatMap((v) => Ok('Value: $v'));
      expect(flatMapped, const Ok<String>('Value: 42'));

      final whenResult = result.when(
        ok: (v) => 'Success $v',
        err: (f) => 'Failed',
      );
      expect(whenResult, 'Success 42');
    });

    test('Err handles failure, map and flatMap', () {
      const failure = NetworkFailure();
      const result = Err<int>(failure);

      expect(result.isOk, isFalse);
      expect(result.isErr, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.failureOrNull, failure);

      final mapped = result.map((v) => v * 2);
      expect(mapped, const Err<int>(failure));

      final flatMapped = result.flatMap((v) => Ok('Value: $v'));
      expect(flatMapped, const Err<String>(failure));

      final whenResult = result.when(
        ok: (v) => 'Success',
        err: (f) => 'Failed: ${f.code}',
      );
      expect(whenResult, 'Failed: network');
    });

    test('Typed failures hold correct codes and properties', () {
      expect(const TimeoutFailure().code, 'timeout');
      expect(const UnauthenticatedFailure().code, 'unauthenticated');
      expect(const PermissionFailure().code, 'permission_denied');
      expect(const EntitlementFailure('claims').feature, 'claims');
      const rateLimit = RateLimitedFailure(Duration(seconds: 30));
      expect(rateLimit.retryAfter.inSeconds, 30);
      const validation = ValidationFailure({'field': 'error'});
      expect(validation.fields['field'], 'error');
      expect(const ConflictFailure().code, 'conflict');
      expect(const NotFoundFailure().code, 'not_found');
      expect(const UnknownFailure().code, 'unknown');
      expect(const SchemaOutdatedFailure().code, 'schema_outdated');
      expect(const EvidenceIntegrityFailure().code, 'evidence_hash_mismatch');
      expect(const EvidenceTooLargeFailure().code, 'evidence_too_large');
      expect(const LocationUnavailableFailure().code, 'location_unavailable');
      expect(const ClaimClosedFailure().code, 'claim_closed');
      expect(const IllegalTransitionFailure().code, 'illegal_transition');
      expect(const TenantMismatchFailure().code, 'tenant_mismatch');
      expect(const OfferTakenFailure().code, 'offer_taken');
      expect(const OfferExpiredFailure().code, 'offer_expired');
      expect(const MaintenanceFailure().code, 'maintenance');
      expect(const UpdateRequiredFailure().code, 'update_required');
      expect(const AppCheckFailure().code, 'app_check_failed');
    });
  });
}
