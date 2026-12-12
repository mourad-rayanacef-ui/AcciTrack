import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';

abstract interface class ClaimDraftRepository {
  Stream<List<ClaimDraft>> watchDrafts({required String ownerUid});

  Stream<List<ClaimDraft>> watchQueuedDrafts({required String ownerUid});

  Future<Result<List<ClaimDraft>>> getDrafts({required String ownerUid});

  Future<Result<ClaimDraft?>> getDraftById(String draftId);

  Future<Result<ClaimDraft>> saveDraft(ClaimDraft draft);

  Future<Result<void>> deleteDraft(String draftId);
}
