import 'package:equatable/equatable.dart';

final class EvidenceLink extends Equatable {
  const EvidenceLink({
    required this.id,
    required this.evidenceId,
    required this.slotKey,
    required this.attachedAt,
    this.draftId,
    this.claimId,
    this.addedLater = false,
  });

  final String id;
  final String evidenceId;
  final String slotKey;
  final DateTime attachedAt;
  final String? draftId;
  final String? claimId;
  final bool addedLater;

  @override
  List<Object?> get props => [
        id,
        evidenceId,
        draftId,
        claimId,
        slotKey,
        addedLater,
        attachedAt,
      ];
}
