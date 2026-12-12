import 'dart:async';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/error/error_mapper.dart';
import 'package:mobile/core/error/failure.dart';

void main() {
  group('ErrorMapper', () {
    test('returns existing failure untouched', () {
      const original = NetworkFailure();
      final mapped = ErrorMapper.fromException(original);
      expect(mapped, original);
    });

    test('maps TimeoutException to TimeoutFailure', () {
      final mapped = ErrorMapper.fromException(TimeoutException('Timed out'));
      expect(mapped, isA<TimeoutFailure>());
    });

    test('maps SocketException to NetworkFailure', () {
      final mapped =
          ErrorMapper.fromException(const SocketException('No route'));
      expect(mapped, isA<NetworkFailure>());
    });

    test('maps string exception with permission to PermissionFailure', () {
      final mapped =
          ErrorMapper.fromException(Exception('Permission denied for user'));
      expect(mapped, isA<PermissionFailure>());
    });

    test('maps string exception with auth to UnauthenticatedFailure', () {
      final mapped =
          ErrorMapper.fromException(Exception('Unauthenticated request'));
      expect(mapped, isA<UnauthenticatedFailure>());
    });

    test('maps string exception with not found to NotFoundFailure', () {
      final mapped = ErrorMapper.fromException(Exception('Document not found'));
      expect(mapped, isA<NotFoundFailure>());
    });

    test('maps general exception to UnknownFailure', () {
      final mapped = ErrorMapper.fromException(Exception('Random glitch'));
      expect(mapped, isA<UnknownFailure>());
    });
  });
}
