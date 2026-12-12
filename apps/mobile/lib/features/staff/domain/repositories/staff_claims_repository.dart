import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/staff/domain/entities/staff_queue_models.dart';

abstract interface class StaffClaimsRepository {
  Future<Result<StaffQueuePage>> fetchQueuePage({
    required String insurerId,
    required StaffQueueTab tab,
    String? adjusterUid,
    String? branchId,
    StaffQueueFilter filter = const StaffQueueFilter(),
    Object? cursor,
    int limit = 25,
  });

  Future<Result<StaffQueueCounts>> fetchQueueCounts({
    required String insurerId,
    required String adjusterUid,
    String? branchId,
  });

  Future<Result<ClaimDetailBundle>> loadCaseReviewParallel(String claimId);

  Future<Result<ClaimSummary>> assignClaim({
    required String claimId,
    required String adjusterUid,
    required String adjusterName,
  });

  Future<Result<ClaimSummary>> requestInfo({
    required String claimId,
    required List<InfoRequestItemInput> items,
    String? message,
  });

  Future<Result<ClaimSummary>> rejectClaim({
    required String claimId,
    required String reasonCode,
    required String note,
  });

  Future<Result<ClaimSummary>> approveClaim({
    required String claimId,
    required ApproveVisitInput officeVisit,
  });

  Future<Result<ClaimSummary>> closeClaim({
    required String claimId,
  });

  Future<Result<String>> verifyPolicy({
    required String claimId,
    required String vehicleId,
    required String result,
    String? note,
  });

  Future<Result<PlateCheckResult>> setPlateCheck({
    required String claimId,
    required String result,
  });
}
