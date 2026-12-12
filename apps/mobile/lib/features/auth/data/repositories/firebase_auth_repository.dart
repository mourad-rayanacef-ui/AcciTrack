import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/auth/domain/entities/auth_user.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/shared/domain/user_role.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, [FirebaseFirestore? firestore])
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final fb.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  AuthUser? get currentUser {
    final fbUser = _auth.currentUser;
    if (fbUser == null) return null;
    return AuthUser(
      uid: fbUser.uid,
      phone: fbUser.phoneNumber,
      email: fbUser.email,
      displayName: fbUser.displayName,
    );
  }

  @override
  Stream<AuthUser?> watchAuthState() {
    return _auth.idTokenChanges().asyncMap((fbUser) async {
      if (fbUser == null) return null;
      return _mapFirebaseUserAsync(fbUser);
    });
  }

  Future<AuthUser> _mapFirebaseUserAsync(fb.User user) async {
    final tokenResult = await user.getIdTokenResult();
    final roleStr = tokenResult.claims?['role'] as String?;
    final role = switch (roleStr) {
      'adjuster' => UserRole.adjuster,
      'tow_driver' => UserRole.towDriver,
      'admin' => UserRole.admin,
      'platform_admin' => UserRole.platformAdmin,
      _ => UserRole.driver,
    };

    var consentVersion = 0;
    var hasCompletedProfile = false;
    var displayName = user.displayName;
    var insurerId = tokenResult.claims?['insurerId'] as String?;
    var branchId = tokenResult.claims?['branchId'] as String?;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data() ?? {};
        insurerId ??= data['insurerId'] as String?;
        branchId ??= data['branchId'] as String?;
        final consent = (data['consent'] as Map<String, dynamic>?) ?? {};
        final cVersion = consent['version'];
        if (cVersion is int) {
          consentVersion = cVersion;
        } else if (cVersion != null) {
          consentVersion = int.tryParse(cVersion.toString()) ?? consentVersion;
        }

        final name =
            (data['displayName'] as String?) ?? (data['fullName'] as String?);
        if (name != null && name.isNotEmpty) {
          displayName = name;
        }

        if (displayName != null &&
            displayName.trim().length >= 2 &&
            consentVersion > 0) {
          hasCompletedProfile = true;
        }
      }
    } catch (_) {}

    return AuthUser(
      uid: user.uid,
      phone: user.phoneNumber,
      email: user.email,
      displayName: displayName,
      role: role,
      hasCompletedProfile: hasCompletedProfile,
      consentVersion: consentVersion,
      insurerId: insurerId,
      branchId: branchId,
    );
  }

  @override
  Future<Result<String>> verifyPhoneNumber({
    required String phoneNumber,
    Duration timeout = const Duration(seconds: 60),
    int? forceResendingToken,
  }) async {
    final completer = Completer<Result<String>>();

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: timeout,
        forceResendingToken: forceResendingToken,
        verificationCompleted: (fb.PhoneAuthCredential credential) async {
          try {
            await _auth.signInWithCredential(credential);
          } catch (_) {}
        },
        verificationFailed: (fb.FirebaseAuthException e) {
          if (!completer.isCompleted) {
            completer.complete(Err(_mapAuthException(e)));
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          if (!completer.isCompleted) {
            completer.complete(Ok(verificationId));
          }
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          if (!completer.isCompleted) {
            completer.complete(Ok(verificationId));
          }
        },
      );
    } catch (e) {
      if (!completer.isCompleted) {
        if (e is fb.FirebaseAuthException) {
          completer.complete(Err(_mapAuthException(e)));
        } else {
          completer.complete(Err(UnknownFailure(cause: e)));
        }
      }
    }

    return completer.future;
  }

  @override
  Future<Result<AuthUser>> signInWithSmsCode({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final credential = fb.PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      final fbUser = userCredential.user;
      if (fbUser == null) {
        return const Err(AuthFailure('user_null'));
      }
      return Ok(await _mapFirebaseUserAsync(fbUser));
    } on fb.FirebaseAuthException catch (e) {
      return Err(_mapAuthException(e));
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<AuthUser>> signInWithCompanyId({
    required String companyId,
    required String accessCode,
  }) async {
    final normalizedId = companyId.trim().toUpperCase();
    final syntheticEmail = '$normalizedId@id.accitrack.app';

    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: syntheticEmail,
        password: accessCode,
      );
      final fbUser = userCredential.user;
      if (fbUser == null) {
        return const Err(AuthFailure('user_null'));
      }

      final mappedUser = await _mapFirebaseUserAsync(fbUser);
      return Ok(mappedUser);
    } on fb.FirebaseAuthException catch (e) {
      return Err(_mapAuthException(e));
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _auth.signOut();
      return const Ok(null);
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  Failure _mapAuthException(fb.FirebaseAuthException e) {
    return switch (e.code) {
      'invalid-phone-number' =>
        const ValidationFailure({'phone': 'Invalid phone number'}),
      'invalid-verification-code' =>
        const AuthFailure('invalid_verification_code'),
      'session-expired' => const AuthFailure('session_expired'),
      'quota-exceeded' || 'too-many-requests' =>
        const RateLimitedFailure(Duration(minutes: 60)),
      'network-request-failed' => const NetworkFailure(),
      'user-disabled' => const AuthFailure('user_disabled'),
      'user-not-found' || 'wrong-password' || 'invalid-credential' =>
        const AuthFailure('invalid_credentials'),
      _ => AuthFailure(e.code),
    };
  }
}
