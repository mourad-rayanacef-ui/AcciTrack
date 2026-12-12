import 'dart:async';
import 'dart:io';
import 'package:mobile/core/error/failure.dart';

abstract final class ErrorMapper {
  static Failure fromException(Object exception, [StackTrace? stackTrace]) {
    if (exception is Failure) {
      return exception;
    }

    if (exception is TimeoutException) {
      return TimeoutFailure(cause: exception);
    }

    if (exception is SocketException) {
      return NetworkFailure(cause: exception);
    }

    final message = exception.toString().toLowerCase();
    if (message.contains('network') || message.contains('connection')) {
      return NetworkFailure(cause: exception);
    }

    if (message.contains('permission') || message.contains('denied')) {
      return PermissionFailure(cause: exception);
    }

    if (message.contains('unauthenticated') || message.contains('auth')) {
      return UnauthenticatedFailure(cause: exception);
    }

    if (message.contains('not found') || message.contains('not-found')) {
      return NotFoundFailure(cause: exception);
    }

    return UnknownFailure(cause: exception);
  }
}
