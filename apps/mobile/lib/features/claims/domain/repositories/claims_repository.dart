import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';

abstract interface class ClaimsRepository {
  Future<Result<List<ClaimSummary>>> getClaims({
    String? driverUid,
    ClaimStatus? status,
  });

  Future<Result<ClaimSummary>> getClaimById(String id);

  Future<Result<List<ClaimSummary>>> getActiveClaims({String? driverUid});

  Future<Result<ClaimSummary>> saveClaim(ClaimSummary claim);

  Stream<List<ClaimSummary>> watchDriverClaims({
    required String driverUid,
    int limit = 25,
  });

  Future<Result<ClaimsPage>> fetchDriverClaimsPage({
    required String driverUid,
    Object? cursor,
    int limit = 25,
  });

  Future<Result<ClaimDetailBundle>> loadClaimDetailParallel(String claimId);

  Future<Result<void>> withdrawClaim({
    required String claimId,
    String? reason,
  });
}
