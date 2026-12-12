import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure(this.code, {this.cause});
  final String code;
  final Object? cause;

  @override
  List<Object?> get props => [code, cause];
}

final class NetworkFailure extends Failure {
  const NetworkFailure({super.cause}) : super('network');
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure({super.cause}) : super('timeout');
}

final class UnauthenticatedFailure extends Failure {
  const UnauthenticatedFailure({super.cause}) : super('unauthenticated');
}

final class PermissionFailure extends Failure {
  const PermissionFailure({super.cause}) : super('permission_denied');
}

final class EntitlementFailure extends Failure {
  const EntitlementFailure(this.feature, {super.cause})
      : super('entitlement_required');
  final String feature;

  @override
  List<Object?> get props => [code, cause, feature];
}

final class RateLimitedFailure extends Failure {
  const RateLimitedFailure(this.retryAfter, {super.cause})
      : super('rate_limited');
  final Duration retryAfter;

  @override
  List<Object?> get props => [code, cause, retryAfter];
}

final class ValidationFailure extends Failure {
  const ValidationFailure(this.fields, {super.cause}) : super('validation');
  final Map<String, String> fields;

  @override
  List<Object?> get props => [code, cause, fields];
}

final class ConflictFailure extends Failure {
  const ConflictFailure({super.cause}) : super('conflict');
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure({super.cause}) : super('not_found');
}

final class UnknownFailure extends Failure {
  const UnknownFailure({this.message, super.cause}) : super('unknown');
  final String? message;

  @override
  List<Object?> get props => [code, cause, message];
}

final class SchemaOutdatedFailure extends Failure {
  const SchemaOutdatedFailure({super.cause}) : super('schema_outdated');
}

final class EvidenceIntegrityFailure extends Failure {
  const EvidenceIntegrityFailure({super.cause})
      : super('evidence_hash_mismatch');
}

final class EvidenceTooLargeFailure extends Failure {
  const EvidenceTooLargeFailure({super.cause}) : super('evidence_too_large');
}

final class LocationUnavailableFailure extends Failure {
  const LocationUnavailableFailure({super.cause})
      : super('location_unavailable');
}

final class ClaimClosedFailure extends Failure {
  const ClaimClosedFailure({super.cause}) : super('claim_closed');
}

final class IllegalTransitionFailure extends Failure {
  const IllegalTransitionFailure({super.cause}) : super('illegal_transition');
}

final class TenantMismatchFailure extends Failure {
  const TenantMismatchFailure({super.cause}) : super('tenant_mismatch');
}

final class OfferTakenFailure extends Failure {
  const OfferTakenFailure({super.cause}) : super('offer_taken');
}

final class OfferExpiredFailure extends Failure {
  const OfferExpiredFailure({super.cause}) : super('offer_expired');
}

final class MaintenanceFailure extends Failure {
  const MaintenanceFailure({super.cause}) : super('maintenance');
}

final class UpdateRequiredFailure extends Failure {
  const UpdateRequiredFailure({super.cause}) : super('update_required');
}

final class AppCheckFailure extends Failure {
  const AppCheckFailure({super.cause}) : super('app_check_failed');
}

final class LockoutFailure extends Failure {
  const LockoutFailure(this.remainingSeconds, {super.cause}) : super('lockout');
  final int remainingSeconds;

  @override
  List<Object?> get props => [code, cause, remainingSeconds];
}

final class InvalidPinFailure extends Failure {
  const InvalidPinFailure(this.attemptsRemaining, {super.cause})
      : super('invalid_pin');
  final int attemptsRemaining;

  @override
  List<Object?> get props => [code, cause, attemptsRemaining];
}

final class DatabaseFailure extends Failure {
  const DatabaseFailure({super.cause}) : super('database_error');
}

final class AuthFailure extends Failure {
  const AuthFailure(super.code, {super.cause});
}
