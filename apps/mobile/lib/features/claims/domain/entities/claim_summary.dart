import 'package:equatable/equatable.dart';
import 'package:mobile/core/prototype/prototype.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';

final class ClaimInfoRequest extends Equatable {
  const ClaimInfoRequest({
    required this.status,
    required this.itemCount,
    required this.requestedAt,
    required this.message,
  });

  final String status;
  final int itemCount;
  final DateTime requestedAt;
  final String message;

  ClaimInfoRequest clone() => ClaimInfoRequest(
        status: status,
        itemCount: itemCount,
        requestedAt: requestedAt,
        message: message,
      );

  @override
  List<Object?> get props => [status, itemCount, requestedAt, message];
}

final class ClaimDecision extends Equatable {
  const ClaimDecision({
    required this.type,
    required this.decidedAt,
    this.reasonCode,
    this.note,
    this.approvedAmountDzd,
  });

  final String type;
  final DateTime decidedAt;
  final String? reasonCode;
  final String? note;
  final int? approvedAmountDzd;

  ClaimDecision clone() => ClaimDecision(
        type: type,
        decidedAt: decidedAt,
        reasonCode: reasonCode,
        note: note,
        approvedAmountDzd: approvedAmountDzd,
      );

  @override
  List<Object?> get props => [
        type,
        decidedAt,
        reasonCode,
        note,
        approvedAmountDzd,
      ];
}

final class ClaimOfficeVisit extends Equatable {
  const ClaimOfficeVisit({
    required this.branchId,
    required this.windowStart,
    required this.windowEnd,
    required this.documents,
    required this.instructions,
    required this.status,
  });

  final String branchId;
  final DateTime windowStart;
  final DateTime windowEnd;
  final List<String> documents;
  final String instructions;
  final String status;

  ClaimOfficeVisit clone() => ClaimOfficeVisit(
        branchId: branchId,
        windowStart: windowStart,
        windowEnd: windowEnd,
        documents: List.unmodifiable(documents),
        instructions: instructions,
        status: status,
      );

  @override
  List<Object?> get props => [
        branchId,
        windowStart,
        windowEnd,
        documents,
        instructions,
        status,
      ];
}

final class ClaimLastMessage extends Equatable {
  const ClaimLastMessage({
    required this.text,
    required this.senderRole,
    required this.at,
  });

  final String text;
  final String senderRole;
  final DateTime at;

  ClaimLastMessage clone() => ClaimLastMessage(
        text: text,
        senderRole: senderRole,
        at: at,
      );

  @override
  List<Object?> get props => [text, senderRole, at];
}

final class PlateCheckResult extends Equatable {
  const PlateCheckResult({
    required this.result,
    this.by,
    this.at,
  });

  final String result;
  final String? by;
  final DateTime? at;

  PlateCheckResult clone() => PlateCheckResult(
        result: result,
        by: by,
        at: at,
      );

  @override
  List<Object?> get props => [result, by, at];
}

final class ClaimSummary extends Equatable implements Prototype<ClaimSummary> {
  const ClaimSummary({
    required this.id,
    required this.claimNumber,
    required this.driverUid,
    required this.driverName,
    required this.plateKey,
    required this.vehicleLabel,
    required this.insurerId,
    required this.branchId,
    required this.status,
    required this.statusUpdatedAt,
    required this.submittedAt,
    required this.createdAt,
    required this.updatedAt,
    this.vehicleId,
    this.driverPhone,
    this.accidentAt,
    this.deadlineAt,
    this.declaredLate = false,
    this.hasInjuries,
    this.evidenceCount = 0,
    this.addedLaterCount = 0,
    this.policyVerificationStatus = 'verified',
    this.plateCheck,
    this.assignedAdjusterUid,
    this.assignedAdjusterName,
    this.infoRequest,
    this.decision,
    this.officeVisit,
    this.lastMessage,
    this.unreadForDriver = 0,
    this.unreadForStaff = 0,
  });

  final String id;
  final String claimNumber;
  final String driverUid;
  final String driverName;
  final String? driverPhone;
  final String? vehicleId;
  final String plateKey;
  final String vehicleLabel;
  final String insurerId;
  final String branchId;
  final ClaimStatus status;
  final DateTime statusUpdatedAt;
  final DateTime? accidentAt;
  final DateTime submittedAt;
  final DateTime? deadlineAt;
  final bool declaredLate;
  final bool? hasInjuries;
  final int evidenceCount;
  final int addedLaterCount;
  final String policyVerificationStatus;
  final PlateCheckResult? plateCheck;
  final String? assignedAdjusterUid;
  final String? assignedAdjusterName;
  final ClaimInfoRequest? infoRequest;
  final ClaimDecision? decision;
  final ClaimOfficeVisit? officeVisit;
  final ClaimLastMessage? lastMessage;
  final int unreadForDriver;
  final int unreadForStaff;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  ClaimSummary clone() => ClaimSummary(
        id: id,
        claimNumber: claimNumber,
        driverUid: driverUid,
        driverName: driverName,
        driverPhone: driverPhone,
        vehicleId: vehicleId,
        plateKey: plateKey,
        vehicleLabel: vehicleLabel,
        insurerId: insurerId,
        branchId: branchId,
        status: status,
        statusUpdatedAt: statusUpdatedAt,
        accidentAt: accidentAt,
        submittedAt: submittedAt,
        deadlineAt: deadlineAt,
        declaredLate: declaredLate,
        hasInjuries: hasInjuries,
        evidenceCount: evidenceCount,
        addedLaterCount: addedLaterCount,
        policyVerificationStatus: policyVerificationStatus,
        plateCheck: plateCheck?.clone(),
        assignedAdjusterUid: assignedAdjusterUid,
        assignedAdjusterName: assignedAdjusterName,
        infoRequest: infoRequest?.clone(),
        decision: decision?.clone(),
        officeVisit: officeVisit?.clone(),
        lastMessage: lastMessage?.clone(),
        unreadForDriver: unreadForDriver,
        unreadForStaff: unreadForStaff,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  ClaimSummary copyWith({
    String? id,
    String? claimNumber,
    String? driverUid,
    String? driverName,
    String? driverPhone,
    String? vehicleId,
    String? plateKey,
    String? vehicleLabel,
    String? insurerId,
    String? branchId,
    ClaimStatus? status,
    DateTime? statusUpdatedAt,
    DateTime? accidentAt,
    DateTime? submittedAt,
    DateTime? deadlineAt,
    bool? declaredLate,
    bool? hasInjuries,
    int? evidenceCount,
    int? addedLaterCount,
    String? policyVerificationStatus,
    PlateCheckResult? plateCheck,
    String? assignedAdjusterUid,
    String? assignedAdjusterName,
    ClaimInfoRequest? infoRequest,
    ClaimDecision? decision,
    ClaimOfficeVisit? officeVisit,
    ClaimLastMessage? lastMessage,
    int? unreadForDriver,
    int? unreadForStaff,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ClaimSummary(
      id: id ?? this.id,
      claimNumber: claimNumber ?? this.claimNumber,
      driverUid: driverUid ?? this.driverUid,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
      vehicleId: vehicleId ?? this.vehicleId,
      plateKey: plateKey ?? this.plateKey,
      vehicleLabel: vehicleLabel ?? this.vehicleLabel,
      insurerId: insurerId ?? this.insurerId,
      branchId: branchId ?? this.branchId,
      status: status ?? this.status,
      statusUpdatedAt: statusUpdatedAt ?? this.statusUpdatedAt,
      accidentAt: accidentAt ?? this.accidentAt,
      submittedAt: submittedAt ?? this.submittedAt,
      deadlineAt: deadlineAt ?? this.deadlineAt,
      declaredLate: declaredLate ?? this.declaredLate,
      hasInjuries: hasInjuries ?? this.hasInjuries,
      evidenceCount: evidenceCount ?? this.evidenceCount,
      addedLaterCount: addedLaterCount ?? this.addedLaterCount,
      policyVerificationStatus:
          policyVerificationStatus ?? this.policyVerificationStatus,
      plateCheck: plateCheck ?? this.plateCheck,
      assignedAdjusterUid: assignedAdjusterUid ?? this.assignedAdjusterUid,
      assignedAdjusterName: assignedAdjusterName ?? this.assignedAdjusterName,
      infoRequest: infoRequest ?? this.infoRequest,
      decision: decision ?? this.decision,
      officeVisit: officeVisit ?? this.officeVisit,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadForDriver: unreadForDriver ?? this.unreadForDriver,
      unreadForStaff: unreadForStaff ?? this.unreadForStaff,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        claimNumber,
        driverUid,
        driverName,
        driverPhone,
        vehicleId,
        plateKey,
        vehicleLabel,
        insurerId,
        branchId,
        status,
        statusUpdatedAt,
        accidentAt,
        submittedAt,
        deadlineAt,
        declaredLate,
        hasInjuries,
        evidenceCount,
        addedLaterCount,
        policyVerificationStatus,
        plateCheck,
        assignedAdjusterUid,
        assignedAdjusterName,
        infoRequest,
        decision,
        officeVisit,
        lastMessage,
        unreadForDriver,
        unreadForStaff,
        createdAt,
        updatedAt,
      ];
}
