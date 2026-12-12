import 'package:equatable/equatable.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/domain/entities/evidence_link.dart';

final class StoredEvidenceRecord extends Equatable {
  const StoredEvidenceRecord({
    required this.item,
    this.links = const [],
  });

  final EvidenceItem item;
  final List<EvidenceLink> links;

  bool get isUsed => links.isNotEmpty;

  @override
  List<Object?> get props => [item, links];
}
