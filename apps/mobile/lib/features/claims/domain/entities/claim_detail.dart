import 'package:equatable/equatable.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';

final class ClaimEvent extends Equatable {
  const ClaimEvent({
    required this.id,
    required this.type,
    required this.actorUid,
    required this.actorRole,
    required this.at,
    this.from,
    this.to,
    this.payload = const <String, Object?>{},
  });

  final String id;
  final String type;
  final String actorUid;
  final String actorRole;
  final String? from;
  final String? to;
  final Map<String, Object?> payload;
  final DateTime at;

  @override
  List<Object?> get props => [
        id,
        type,
        actorUid,
        actorRole,
        from,
        to,
        payload,
        at,
      ];
}

final class ClaimEvidenceItem extends Equatable {
  const ClaimEvidenceItem({
    required this.id,
    required this.slotKey,
    required this.kind,
    required this.type,
    required this.storagePath,
    required this.thumbPath,
    required this.sha256,
    required this.originalSha256,
    required this.width,
    required this.height,
    required this.sizeBytes,
    required this.capturedAt,
    required this.uploadedAt,
    this.gps,
    this.addedLater = false,
    this.integrityStatus = 'pending',
    this.isSendingOptimistic = false,
    this.localThumbPath,
  });

  final String id;
  final String slotKey;
  final String kind;
  final String type;
  final String storagePath;
  final String thumbPath;
  final String sha256;
  final String originalSha256;
  final int width;
  final int height;
  final int sizeBytes;
  final DateTime capturedAt;
  final DateTime uploadedAt;
  final Map<String, double>? gps;
  final bool addedLater;
  final String integrityStatus;
  final bool isSendingOptimistic;
  final String? localThumbPath;

  ClaimEvidenceItem copyWith({
    bool? addedLater,
    String? integrityStatus,
    bool? isSendingOptimistic,
    String? localThumbPath,
  }) {
    return ClaimEvidenceItem(
      id: id,
      slotKey: slotKey,
      kind: kind,
      type: type,
      storagePath: storagePath,
      thumbPath: thumbPath,
      sha256: sha256,
      originalSha256: originalSha256,
      width: width,
      height: height,
      sizeBytes: sizeBytes,
      capturedAt: capturedAt,
      uploadedAt: uploadedAt,
      gps: gps,
      addedLater: addedLater ?? this.addedLater,
      integrityStatus: integrityStatus ?? this.integrityStatus,
      isSendingOptimistic: isSendingOptimistic ?? this.isSendingOptimistic,
      localThumbPath: localThumbPath ?? this.localThumbPath,
    );
  }

  @override
  List<Object?> get props => [
        id,
        slotKey,
        kind,
        type,
        storagePath,
        thumbPath,
        sha256,
        originalSha256,
        width,
        height,
        sizeBytes,
        capturedAt,
        uploadedAt,
        gps,
        addedLater,
        integrityStatus,
        isSendingOptimistic,
        localThumbPath,
      ];
}

final class ClaimAnswersBundle extends Equatable {
  const ClaimAnswersBundle({
    this.answers = const <String, Object?>{},
    this.groups = const <String, List<Map<String, Object?>>>{},
    this.vehicleSnapshot = const <String, Object?>{},
    this.notes,
  });

  final Map<String, Object?> answers;
  final Map<String, List<Map<String, Object?>>> groups;
  final Map<String, Object?> vehicleSnapshot;
  final String? notes;

  @override
  List<Object?> get props => [answers, groups, vehicleSnapshot, notes];
}

final class ClaimInfoResponseItem extends Equatable {
  const ClaimInfoResponseItem({
    required this.itemId,
    required this.type,
    required this.label,
    this.text,
    this.evidenceId,
    this.answeredAt,
  });

  final String itemId;
  final String type;
  final String label;
  final String? text;
  final String? evidenceId;
  final DateTime? answeredAt;

  @override
  List<Object?> get props => [
        itemId,
        type,
        label,
        text,
        evidenceId,
        answeredAt,
      ];
}

final class ClaimDetailBundle extends Equatable {
  const ClaimDetailBundle({
    required this.claim,
    this.events = const <ClaimEvent>[],
    this.evidence = const <ClaimEvidenceItem>[],
    this.answers,
    this.infoResponses = const <ClaimInfoResponseItem>[],
  });

  final ClaimSummary claim;
  final List<ClaimEvent> events;
  final List<ClaimEvidenceItem> evidence;
  final ClaimAnswersBundle? answers;
  final List<ClaimInfoResponseItem> infoResponses;

  @override
  List<Object?> get props => [
        claim,
        events,
        evidence,
        answers,
        infoResponses,
      ];
}

final class ClaimsPage extends Equatable {
  const ClaimsPage({
    required this.items,
    required this.hasMore,
    this.nextCursor,
    this.isFromCache = false,
  });

  final List<ClaimSummary> items;
  final bool hasMore;
  final Object? nextCursor;
  final bool isFromCache;

  @override
  List<Object?> get props => [items, hasMore, nextCursor, isFromCache];
}
