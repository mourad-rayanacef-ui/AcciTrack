import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/domain/entities/evidence_link.dart';
import 'package:mobile/features/storage/domain/entities/stored_evidence_record.dart';

abstract interface class StorageRepository {
  Stream<List<StoredEvidenceRecord>> watchEvidenceItems({
    EvidenceType? type,
    String? vehicleId,
  });

  Future<Result<StoredEvidenceRecord>> getEvidenceRecordById(String id);

  Future<Result<List<EvidenceItem>>> getEvidenceItems({
    EvidenceType? type,
    String? vehicleId,
  });

  Future<Result<EvidenceItem>> getEvidenceItemById(String id);

  Future<Result<List<EvidenceLink>>> getEvidenceLinks(String evidenceId);

  Future<Result<EvidenceItem>> addEvidenceItem(EvidenceItem item);

  Future<Result<void>> linkEvidence({
    required String evidenceId,
    required String slotKey,
    String? draftId,
    String? claimId,
    bool addedLater = false,
  });

  Future<Result<void>> unlinkEvidence({
    required String evidenceId,
    required String slotKey,
    String? draftId,
    String? claimId,
  });

  Future<Result<void>> deleteEvidenceItem(String id);

  Future<Result<bool>> isEvidenceUsed(String evidenceId);
}
