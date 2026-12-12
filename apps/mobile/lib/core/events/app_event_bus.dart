import 'dart:async';

import 'package:mobile/core/error/failure.dart';

final class EvidenceAttachedEvent {
  const EvidenceAttachedEvent({
    required this.claimId,
    required this.evidenceIds,
  });

  final String claimId;
  final List<String> evidenceIds;
}

final class EvidenceAttachRejectedEvent {
  const EvidenceAttachRejectedEvent({
    required this.claimId,
    required this.evidenceIds,
    required this.failure,
  });

  final String claimId;
  final List<String> evidenceIds;
  final Failure failure;
}

final class AppEventBus {
  AppEventBus() : _controller = StreamController<Object>.broadcast();

  final StreamController<Object> _controller;

  void fire<E extends Object>(E event) {
    _controller.add(event);
  }

  Stream<E> on<E extends Object>() {
    return _controller.stream.where((event) => event is E).cast<E>();
  }

  void dispose() {
    _controller.close();
  }
}
