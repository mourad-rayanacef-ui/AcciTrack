import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/features/claims/data/repositories/fake_claims_repository.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';

void main() {
  group('FakeClaimsRepository', () {
    late SeedData seedData;
    late FakeClaimsRepository repo;

    setUp(() {
      seedData = SeedData();
      repo = FakeClaimsRepository(seedData);
    });

    test('getClaims returns non-base claims', () async {
      final res = await repo.getClaims();
      expect(res.isOk, isTrue);
      final claims = res.valueOrNull!;
      expect(claims.length, 4);
      expect(claims.any((c) => c.status == ClaimStatus.requiresInfo), isTrue);
      expect(claims.any((c) => c.status == ClaimStatus.approved), isTrue);
      expect(claims.any((c) => c.status == ClaimStatus.underReview), isTrue);
      expect(claims.any((c) => c.status == ClaimStatus.draft), isTrue);
    });

    test('getClaimById returns matching claim or error', () async {
      final res = await repo.getClaimById('clm_01');
      expect(res.isOk, isTrue);
      expect(res.valueOrNull!.claimNumber, 'AT-2026-0148');

      final err = await repo.getClaimById('clm_999');
      expect(err.isErr, isTrue);
    });

    test('getActiveClaims filters out closed and withdrawn', () async {
      final res = await repo.getActiveClaims();
      expect(res.isOk, isTrue);
      expect(res.valueOrNull!.length, 4);
    });
  });
}
