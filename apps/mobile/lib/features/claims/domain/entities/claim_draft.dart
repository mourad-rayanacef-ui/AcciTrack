import 'package:equatable/equatable.dart';
import 'package:mobile/core/prototype/deep_copy.dart';
import 'package:mobile/core/prototype/prototype.dart';
import 'package:mobile/core/utils/uuid.dart';

final class ClaimDraft extends Equatable implements Prototype<ClaimDraft> {
  const ClaimDraft({
    required this.id,
    required this.driverUid,
    required this.createdAt,
    required this.updatedAt,
    this.schemaId = 'claim_default',
    this.schemaVersion = 1,
    this.vehicleId,
    this.currentStep = 1,
    this.status = 'draft',
    String? clientRequestId,
    this.serverClaimId,
    this.answers = const {},
    this.groups = const {},
    this.evidenceSlots = const {},
    this.declarationAccepted = false,
    this.signatureStrokes = const [],
    this.signatureData,
  }) : clientRequestId = clientRequestId ?? id;

  factory ClaimDraft.create({
    required String driverUid,
    required DateTime now,
    String? id,
    String schemaId = 'claim_default',
    int schemaVersion = 1,
    String? vehicleId,
    int currentStep = 1,
    Map<String, dynamic> answers = const {},
  }) {
    final draftId = id ?? generateUuidV4();
    return ClaimDraft(
      id: draftId,
      driverUid: driverUid,
      schemaId: schemaId,
      schemaVersion: schemaVersion,
      vehicleId: vehicleId,
      currentStep: currentStep,
      clientRequestId: generateUuidV4(),
      answers: answers,
      createdAt: now,
      updatedAt: now,
    );
  }

  final String id;
  final String driverUid;
  final String schemaId;
  final int schemaVersion;
  final String? vehicleId;
  final int currentStep;
  final String status;
  final String clientRequestId;
  final String? serverClaimId;
  final Map<String, dynamic> answers;
  final Map<String, List<Map<String, dynamic>>> groups;
  final Map<String, List<String>> evidenceSlots;
  final bool declarationAccepted;
  final List<List<double>> signatureStrokes;
  final Map<String, dynamic>? signatureData;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  ClaimDraft clone() {
    final clonedAnswers = _deepCopyStringMap(answers);
    final clonedGroups = <String, List<Map<String, dynamic>>>{
      for (final entry in groups.entries)
        entry.key: [
          for (final item in entry.value) _deepCopyStringMap(item),
        ],
    };
    final clonedSlots = <String, List<String>>{
      for (final entry in evidenceSlots.entries)
        entry.key: List<String>.from(entry.value),
    };
    final clonedStrokes = <List<double>>[
      for (final s in signatureStrokes) List<double>.from(s),
    ];

    return ClaimDraft(
      id: id,
      driverUid: driverUid,
      schemaId: schemaId,
      schemaVersion: schemaVersion,
      vehicleId: vehicleId,
      currentStep: currentStep,
      status: status,
      clientRequestId: clientRequestId,
      serverClaimId: serverClaimId,
      answers: clonedAnswers,
      groups: clonedGroups,
      evidenceSlots: clonedSlots,
      declarationAccepted: declarationAccepted,
      signatureStrokes: clonedStrokes,
      signatureData:
          signatureData == null ? null : _deepCopyStringMap(signatureData!),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static Map<String, dynamic> _deepCopyStringMap(Map<String, dynamic> source) {
    final copied = deepCopy(source);
    if (copied is Map) {
      return Map<String, dynamic>.from(
        copied.map((k, v) => MapEntry(k.toString(), _normalizeCopy(v))),
      );
    }
    return <String, dynamic>{};
  }

  static Object? _normalizeCopy(Object? v) => switch (v) {
        final Map<Object?, Object?> m => Map<String, dynamic>.from(
            m.map((k, val) => MapEntry(k.toString(), _normalizeCopy(val))),
          ),
        final List<Object?> l => [for (final item in l) _normalizeCopy(item)],
        _ => v,
      };

  ClaimDraft copyWith({
    String? id,
    String? driverUid,
    String? schemaId,
    int? schemaVersion,
    String? vehicleId,
    int? currentStep,
    String? status,
    String? clientRequestId,
    String? serverClaimId,
    Map<String, dynamic>? answers,
    Map<String, List<Map<String, dynamic>>>? groups,
    Map<String, List<String>>? evidenceSlots,
    bool? declarationAccepted,
    List<List<double>>? signatureStrokes,
    Map<String, dynamic>? signatureData,
    bool clearSignature = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ClaimDraft(
      id: id ?? this.id,
      driverUid: driverUid ?? this.driverUid,
      schemaId: schemaId ?? this.schemaId,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      vehicleId: vehicleId ?? this.vehicleId,
      currentStep: currentStep ?? this.currentStep,
      status: status ?? this.status,
      clientRequestId: clientRequestId ?? this.clientRequestId,
      serverClaimId: serverClaimId ?? this.serverClaimId,
      answers: answers ?? this.answers,
      groups: groups ?? this.groups,
      evidenceSlots: evidenceSlots ?? this.evidenceSlots,
      declarationAccepted: declarationAccepted ?? this.declarationAccepted,
      signatureStrokes: clearSignature
          ? const []
          : (signatureStrokes ?? this.signatureStrokes),
      signatureData:
          clearSignature ? null : (signatureData ?? this.signatureData),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        driverUid,
        schemaId,
        schemaVersion,
        vehicleId,
        currentStep,
        status,
        clientRequestId,
        serverClaimId,
        answers,
        groups,
        evidenceSlots,
        declarationAccepted,
        signatureStrokes,
        signatureData,
        createdAt,
        updatedAt,
      ];
}
