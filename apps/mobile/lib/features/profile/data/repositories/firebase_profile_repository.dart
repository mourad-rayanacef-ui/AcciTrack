import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/profile/domain/entities/user_profile.dart';
import 'package:mobile/features/profile/domain/repositories/profile_repository.dart';

class FirebaseProfileRepository implements ProfileRepository {
  FirebaseProfileRepository({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _functions = functions ??
            FirebaseFunctions.instanceFor(region: 'africa-south1'),
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;
  final FirebaseAuth _auth;

  @override
  Future<Result<UserProfile>> getProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) {
        return Ok(UserProfile(uid: uid, displayName: ''));
      }
      return Ok(_fromFirestore(doc));
    } catch (e) {
      return Err<UserProfile>(NetworkFailure(cause: e));
    }
  }

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? _fromFirestore(doc) : null);
  }

  @override
  Future<Result<void>> completeProfile({
    required int consentVersion,
    required String fullName,
    required String preferredLanguage,
    bool analyticsConsent = false,
  }) async {
    try {
      final callable = _functions.httpsCallable('completeProfile');
      await callable.call<dynamic>({
        'consentVersion': consentVersion,
        'fullName': fullName,
        'preferredLanguage': preferredLanguage,
        'analyticsConsent': analyticsConsent,
      });
      return const Ok(null);
    } on FirebaseFunctionsException catch (e) {
      debugPrint('[FirebaseProfileRepository] FirebaseFunctionsException: ${e.code} / ${e.message} / ${e.details}');
      final failure = switch (e.code) {
        'permission-denied' => PermissionFailure(cause: e),
        'unauthenticated' => UnauthenticatedFailure(cause: e),
        'invalid-argument' => ValidationFailure(const {}, cause: e),
        'resource-exhausted' =>
          RateLimitedFailure(const Duration(minutes: 60), cause: e),
        'not-found' => NotFoundFailure(cause: e),
        'unavailable' || 'deadline-exceeded' => NetworkFailure(cause: e),
        _ => UnknownFailure(message: '${e.code}: ${e.message}', cause: e),
      };
      return Err<void>(failure);
    } catch (e, stack) {
      debugPrint('[FirebaseProfileRepository] Generic exception: $e\n$stack');
      return Err<void>(UnknownFailure(message: e.toString(), cause: e));
    }
  }

  @override
  Future<Result<void>> updateProfile({
    String? displayName,
    String? locale,
  }) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) {
        return const Err<void>(UnauthenticatedFailure());
      }
      final updates = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (displayName != null) updates['displayName'] = displayName;
      if (locale != null) updates['locale'] = locale;

      await _firestore.collection('users').doc(uid).update(updates);
      return const Ok(null);
    } catch (e) {
      return Err<void>(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<String>> requestDataExport() async {
    try {
      final callable = _functions.httpsCallable('requestDataExport');
      final res = await callable.call<Map<String, dynamic>>();
      final data = res.data;
      final jobId = data['jobId'] as String? ?? 'queued';
      return Ok(jobId);
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'resource-exhausted') {
        return const Err(RateLimitedFailure(Duration(days: 1)));
      }
      return Err(UnknownFailure(message: e.message ?? e.code, cause: e));
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<void>> deleteAccount({
    required String confirmation,
    String? reason,
  }) async {
    try {
      final callable = _functions.httpsCallable('deleteAccount');
      await callable.call<dynamic>({
        if (reason != null && reason.isNotEmpty) 'reason': reason,
        'confirmation': confirmation,
      });
      return const Ok(null);
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'resource-exhausted') {
        return const Err(RateLimitedFailure(Duration(days: 1)));
      }
      if (e.code == 'invalid-argument') {
        return Err(ValidationFailure(const {}, cause: e));
      }
      return Err(UnknownFailure(message: e.message ?? e.code, cause: e));
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  UserProfile _fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final consent = (data['consent'] as Map<String, dynamic>?) ?? {};
    final displayName = (data['displayName'] as String?) ??
        (data['fullName'] as String?) ??
        '';
    final versionRaw = consent['version'];
    final consentVersion = versionRaw is int
        ? versionRaw
        : int.tryParse(versionRaw?.toString() ?? '') ?? 0;

    return UserProfile(
      uid: doc.id,
      displayName: displayName,
      phone: data['phone'] as String?,
      companyId: data['companyId'] as String?,
      role: (data['role'] as String?) ?? 'driver',
      locale: (data['locale'] as String?) ?? 'ar',
      consentVersion: consentVersion,
      analyticsConsent: (consent['analytics'] as bool?) ?? false,
      isCompleted: displayName.trim().length >= 2 && consentVersion > 0,
    );
  }
}
