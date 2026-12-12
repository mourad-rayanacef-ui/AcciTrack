import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/result/result.dart';

final class FirebaseCommandTransport implements CommandTransport {
  FirebaseCommandTransport({
    required AppDatabase db,
    FirebaseStorage? storage,
    FirebaseFunctions? functions,
  })  : _db = db,
        _storage = storage,
        _functions = functions;

  static const int maxStagingBytes = 2 * 1024 * 1024;
  static const String functionsRegion = 'africa-south1';

  final AppDatabase _db;
  final FirebaseStorage? _storage;
  final FirebaseFunctions? _functions;

  FirebaseStorage get _effectiveStorage =>
      _storage ?? FirebaseStorage.instance;

  FirebaseFunctions get _effectiveFunctions =>
      _functions ?? FirebaseFunctions.instanceFor(region: functionsRegion);

  @override
  Future<Result<String>> uploadEvidence({
    required String evidenceId,
    required String uid,
  }) async {
    try {
      final row = await (_db.select(_db.evidenceTable)
            ..where((t) => t.id.equals(evidenceId))
            ..limit(1))
          .getSingleOrNull();
      if (row == null) {
        return Err(NotFoundFailure(cause: 'Evidence $evidenceId not found'));
      }

      final webpFile = File(row.webpPath);
      final thumbFile = File(row.thumbPath);
      if (!webpFile.existsSync() || !thumbFile.existsSync()) {
        return Err(
          NotFoundFailure(cause: 'Missing WebP or thumb for $evidenceId'),
        );
      }

      if (webpFile.lengthSync() >= maxStagingBytes ||
          thumbFile.lengthSync() >= maxStagingBytes) {
        return const Err(EvidenceTooLargeFailure());
      }

      final stagingPath = 'staging/$uid/$evidenceId.webp';
      final thumbPath = 'staging/$uid/${evidenceId}_thumb.webp';

      final storage = _effectiveStorage;
      await storage.ref(stagingPath).putFile(
            webpFile,
            SettableMetadata(
              contentType: 'image/webp',
              customMetadata: <String, String>{
                'sha256': row.sha256Webp,
                'evidenceId': evidenceId,
              },
            ),
          );

      await storage.ref(thumbPath).putFile(
            thumbFile,
            SettableMetadata(
              contentType: 'image/webp',
              customMetadata: <String, String>{
                'evidenceId': evidenceId,
                'kind': 'thumb',
              },
            ),
          );

      return Ok(stagingPath);
    } on FirebaseException catch (e) {
      return Err(mapFirebaseException(e));
    } catch (e) {
      return Err(UnknownFailure(message: e.toString(), cause: e));
    }
  }

  @override
  Future<Result<SubmittedClaimReceipt>> submitClaim({
    required Map<String, dynamic> payload,
    required String idempotencyKey,
  }) async {
    try {
      final callable = _effectiveFunctions.httpsCallable(
        'submitClaim',
        options: HttpsCallableOptions(timeout: const Duration(seconds: 30)),
      );
      final requestPayload = <String, dynamic>{
        ...payload,
        'clientRequestId': idempotencyKey,
      };
      final response = await callable.call<dynamic>(requestPayload);
      final rawData = response.data;
      if (rawData is! Map) {
        return const Err<SubmittedClaimReceipt>(
          UnknownFailure(message: 'Invalid submitClaim response'),
        );
      }
      final map = _deepConvertMap(rawData);
      return Ok(SubmittedClaimReceipt.fromJson(map));
    } on FirebaseFunctionsException catch (e) {
      return Err(mapFunctionsException(e));
    } on FirebaseException catch (e) {
      return Err(mapFirebaseException(e));
    } catch (e) {
      return Err(UnknownFailure(message: e.toString(), cause: e));
    }
  }

  @override
  Future<Result<void>> attachEvidence({
    required String claimId,
    required String uid,
    required List<String> evidenceIds,
    required String slotKey,
    required String category,
    required String idempotencyKey,
    String? notes,
  }) async {
    try {
      final rows = await (_db.select(_db.evidenceTable)
            ..where((t) => t.id.isIn(evidenceIds)))
          .get();
      if (rows.isEmpty) {
        return const Err(NotFoundFailure(cause: 'Evidence rows missing'));
      }

      const validTypes = {
        'scene',
        'plate',
        'damage',
        'constat',
        'other_party',
        'document',
      };
      final normalizedFallback =
          validTypes.contains(category) ? category : 'document';

      final evidencePayload = rows.map((row) {
        final mappedType =
            validTypes.contains(row.type) ? row.type : normalizedFallback;
        final capturedIso = DateTime.fromMillisecondsSinceEpoch(
          row.capturedAt * 1000,
          isUtc: true,
        ).toIso8601String();
        final stagingPath = row.stagingPath ?? 'staging/$uid/${row.id}.webp';
        final thumbStagingPath = 'staging/$uid/${row.id}_thumb.webp';
        return <String, dynamic>{
          'evidenceId': row.id,
          'slotKey': slotKey,
          'type': mappedType,
          'stagingPath': stagingPath,
          'thumbStagingPath': thumbStagingPath,
          'sha256': row.sha256Webp,
          'originalSha256': row.sha256Original,
          'width': row.width.clamp(320, 4096),
          'height': row.height.clamp(320, 4096),
          'sizeBytes': row.sizeBytes.clamp(1, 2000000),
          'capturedAt': capturedIso,
          'gps': row.lat != null && row.lng != null
              ? <String, dynamic>{
                  'lat': row.lat,
                  'lng': row.lng,
                  'accuracyM': (row.accuracyM ?? 10.0).clamp(0.0, 5000.0),
                }
              : null,
        };
      }).toList(growable: false);

      final callable = _effectiveFunctions.httpsCallable(
        'addEvidenceToClaim',
        options: HttpsCallableOptions(timeout: const Duration(seconds: 30)),
      );
      await callable.call<dynamic>(<String, dynamic>{
        'clientRequestId': idempotencyKey,
        'claimId': claimId,
        'evidence': evidencePayload,
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      });
      return const Ok(null);
    } on FirebaseFunctionsException catch (e) {
      return Err(mapFunctionsException(e));
    } on FirebaseException catch (e) {
      return Err(mapFirebaseException(e));
    } catch (e) {
      return Err(UnknownFailure(message: e.toString(), cause: e));
    }
  }

  static Failure mapFirebaseException(FirebaseException e) {
    return switch (e.code) {
      'unauthenticated' => UnauthenticatedFailure(cause: e),
      'permission-denied' || 'unauthorized' => PermissionFailure(cause: e),
      'not-found' || 'object-not-found' => NotFoundFailure(cause: e),
      'resource-exhausted' => RateLimitedFailure(
          const Duration(seconds: 60),
          cause: e,
        ),
      'deadline-exceeded' => TimeoutFailure(cause: e),
      'unavailable' ||
      'network-request-failed' ||
      'retry-limit-exceeded' =>
        NetworkFailure(cause: e),
      'canceled' || 'cancelled' => TimeoutFailure(cause: e),
      _ => UnknownFailure(message: e.message, cause: e),
    };
  }

  static Failure mapFunctionsException(FirebaseFunctionsException e) {
    final details = e.details is Map ? _deepConvertMap(e.details as Map) : null;
    final domainCode = details?['code']?.toString();

    if (domainCode == 'entitlement_required') {
      return EntitlementFailure(
        details?['feature']?.toString() ?? 'claim_submit',
        cause: e,
      );
    }
    if (domainCode == 'schema_outdated') {
      return SchemaOutdatedFailure(cause: e);
    }
    if (domainCode == 'evidence_hash_mismatch') {
      return EvidenceIntegrityFailure(cause: e);
    }
    if (domainCode == 'evidence_too_large') {
      return EvidenceTooLargeFailure(cause: e);
    }
    if (domainCode == 'validation_failed') {
      return ValidationFailure(_extractFields(details), cause: e);
    }
    if (domainCode == 'rate_limited') {
      return RateLimitedFailure(const Duration(seconds: 60), cause: e);
    }
    if (domainCode == 'claim_closed') {
      return ClaimClosedFailure(cause: e);
    }
    if (domainCode == 'illegal_transition') {
      return IllegalTransitionFailure(cause: e);
    }

    return switch (e.code) {
      'unauthenticated' => UnauthenticatedFailure(cause: e),
      'permission-denied' || 'failed-precondition' =>
        details?['code'] == 'entitlement_required'
            ? EntitlementFailure('claim_submit', cause: e)
            : PermissionFailure(cause: e),
      'invalid-argument' => ValidationFailure(
          _extractFields(details),
          cause: e,
        ),
      'not-found' => NotFoundFailure(cause: e),
      'already-exists' || 'aborted' => ConflictFailure(cause: e),
      'resource-exhausted' => RateLimitedFailure(
          const Duration(seconds: 60),
          cause: e,
        ),
      'deadline-exceeded' => TimeoutFailure(cause: e),
      'unavailable' => NetworkFailure(cause: e),
      _ => UnknownFailure(message: e.message, cause: e),
    };
  }

  static Map<String, String> _extractFields(Map<String, dynamic>? details) {
    final rawFields = details?['fields'];
    if (rawFields is Map) {
      return rawFields.map(
        (k, v) => MapEntry(k.toString(), v?.toString() ?? 'invalid'),
      );
    }
    return const {'form': 'validation_failed'};
  }

  static Map<String, dynamic> _deepConvertMap(Map<dynamic, dynamic> input) {
    return input.map(
      (k, v) => MapEntry(k.toString(), _deepConvertValue(v)),
    );
  }

  static dynamic _deepConvertValue(dynamic value) {
    if (value is Map) return _deepConvertMap(value);
    if (value is List) return value.map(_deepConvertValue).toList();
    return value;
  }
}
