import 'package:equatable/equatable.dart';
import 'package:mobile/core/prototype/prototype.dart';

enum VehicleVerificationStatus {
  unverified,
  verified,
  rejected,
}

final class Vehicle extends Equatable implements Prototype<Vehicle> {
  const Vehicle({
    required this.id,
    required this.ownerUid,
    required this.plate,
    required this.make,
    required this.model,
    required this.year,
    required this.insurerId,
    required this.insurerName,
    required this.policyNumber,
    required this.policyExpiry,
    required this.createdAt,
    required this.updatedAt,
    this.color,
    this.vin,
    this.verificationStatus = VehicleVerificationStatus.unverified,
    this.isPrimary = false,
  });

  final String id;
  final String ownerUid;
  final String plate;
  final String make;
  final String model;
  final int year;
  final String? color;
  final String? vin;
  final String insurerId;
  final String insurerName;
  final String policyNumber;
  final DateTime policyExpiry;
  final VehicleVerificationStatus verificationStatus;
  final bool isPrimary;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get displayName => '$make $model $year';

  @override
  Vehicle clone() => Vehicle(
        id: id,
        ownerUid: ownerUid,
        plate: plate,
        make: make,
        model: model,
        year: year,
        color: color,
        vin: vin,
        insurerId: insurerId,
        insurerName: insurerName,
        policyNumber: policyNumber,
        policyExpiry: policyExpiry,
        verificationStatus: verificationStatus,
        isPrimary: isPrimary,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  Vehicle copyWith({
    String? id,
    String? ownerUid,
    String? plate,
    String? make,
    String? model,
    int? year,
    String? color,
    String? vin,
    String? insurerId,
    String? insurerName,
    String? policyNumber,
    DateTime? policyExpiry,
    VehicleVerificationStatus? verificationStatus,
    bool? isPrimary,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Vehicle(
      id: id ?? this.id,
      ownerUid: ownerUid ?? this.ownerUid,
      plate: plate ?? this.plate,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      color: color ?? this.color,
      vin: vin ?? this.vin,
      insurerId: insurerId ?? this.insurerId,
      insurerName: insurerName ?? this.insurerName,
      policyNumber: policyNumber ?? this.policyNumber,
      policyExpiry: policyExpiry ?? this.policyExpiry,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      isPrimary: isPrimary ?? this.isPrimary,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        ownerUid,
        plate,
        make,
        model,
        year,
        color,
        vin,
        insurerId,
        insurerName,
        policyNumber,
        policyExpiry,
        verificationStatus,
        isPrimary,
        createdAt,
        updatedAt,
      ];
}
