import 'dart:async';
import 'dart:math';

import 'package:mobile/core/connectivity/connectivity_service.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/logging/app_logger.dart';
import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/outbox/outbox_repository.dart';
import 'package:mobile/core/utils/clock.dart';

final class OutboxDrainReport {
  const OutboxDrainReport({
    this.executedCount = 0,
    this.succeededCount = 0,
    this.retriedCount = 0,
    this.failedCount = 0,
    this.skippedOffline = false,
    this.skippedWifiOnly = false,
  });

  final int executedCount;
  final int succeededCount;
  final int retriedCount;
  final int failedCount;
  final bool skippedOffline;
  final bool skippedWifiOnly;
}

final class OutboxWorker {
  OutboxWorker({
    required OutboxRepository repository,
    required CommandTransport transport,
    required ConnectivityService connectivity,
    Clock clock = const SystemClock(),
    AppLogger? logger,
    Random? random,
    bool Function()? isWifiOnlyEnabled,
    Future<void> Function({
      required String draftId,
      required SubmittedClaimReceipt receipt,
    })? onDraftSubmitted,
    Future<void> Function({
      required String draftId,
      required String reason,
    })? onEntitlementBlocked,
    Future<void> Function({
      required String claimId,
      required List<String> evidenceIds,
    })? onEvidenceAttached,
    Future<void> Function({
      required String claimId,
      required List<String> evidenceIds,
      required Failure failure,
    })? onAttachRejected,
    this.maxConcurrentUploads = 2,
  })  : _repository = repository,
        _transport = transport,
        _connectivity = connectivity,
        _clock = clock,
        _logger = logger ?? const ConsoleAppLogger(),
        _random = random ?? Random(),
        _isWifiOnlyEnabled = isWifiOnlyEnabled,
        _onDraftSubmitted = onDraftSubmitted,
        _onEntitlementBlocked = onEntitlementBlocked,
        _onEvidenceAttached = onEvidenceAttached,
        _onAttachRejected = onAttachRejected;

  final OutboxRepository _repository;
  final CommandTransport _transport;
  final ConnectivityService _connectivity;
  final Clock _clock;
  final AppLogger _logger;
  final Random _random;
  final bool Function()? _isWifiOnlyEnabled;
  final Future<void> Function({
    required String draftId,
    required SubmittedClaimReceipt receipt,
  })? _onDraftSubmitted;
  final Future<void> Function({
    required String draftId,
    required String reason,
  })? _onEntitlementBlocked;
  final Future<void> Function({
    required String claimId,
    required List<String> evidenceIds,
  })? _onEvidenceAttached;
  final Future<void> Function({
    required String claimId,
    required List<String> evidenceIds,
    required Failure failure,
  })? _onAttachRejected;
  final int maxConcurrentUploads;

  Future<OutboxDrainReport>? _activeDrain;
  bool _rerunRequested = false;

  Future<OutboxDrainReport> drain() async {
    if (_activeDrain != null) {
      _rerunRequested = true;
      return _activeDrain!;
    }

    final completer = Completer<OutboxDrainReport>();
    _activeDrain = completer.future;

    var executed = 0;
    var succeeded = 0;
    var retried = 0;
    var failed = 0;
    var skippedOffline = false;
    var skippedWifiOnly = false;

    try {
      await _repository.recoverInterrupted();

      do {
        _rerunRequested = false;

        final guard = await _guardExecution();
        if (guard == _GuardDecision.offline) {
          skippedOffline = true;
          break;
        }
        if (guard == _GuardDecision.wifiOnlyBlocked) {
          skippedWifiOnly = true;
          break;
        }

        while (true) {
          final recheck = await _guardExecution();
          if (recheck != _GuardDecision.ok) break;

          final ready = await _loadReady();
          if (ready.isEmpty) break;

          final uploads = ready
              .where((c) => c.type == OutboxCommand.typeUploadEvidence)
              .toList();
          final others = ready
              .where((c) => c.type != OutboxCommand.typeUploadEvidence)
              .toList();

          if (uploads.isNotEmpty) {
            final results = await _executeUploadBatch(uploads);
            for (final r in results) {
              executed += 1;
              switch (r) {
                case _CommandOutcome.done:
                  succeeded += 1;
                case _CommandOutcome.retried:
                  retried += 1;
                case _CommandOutcome.failed:
                  failed += 1;
              }
            }
          }

          for (final cmd in others) {
            final outcome = await _executeSingleCommand(cmd);
            executed += 1;
            switch (outcome) {
              case _CommandOutcome.done:
                succeeded += 1;
              case _CommandOutcome.retried:
                retried += 1;
              case _CommandOutcome.failed:
                failed += 1;
            }
          }
        }
      } while (_rerunRequested);

      final report = OutboxDrainReport(
        executedCount: executed,
        succeededCount: succeeded,
        retriedCount: retried,
        failedCount: failed,
        skippedOffline: skippedOffline,
        skippedWifiOnly: skippedWifiOnly,
      );
      completer.complete(report);
      return report;
    } catch (e, st) {
      _logger.error('Outbox drain crashed', e, st);
      completer.completeError(e, st);
      rethrow;
    } finally {
      _activeDrain = null;
    }
  }

  Future<List<OutboxCommand>> _loadReady() async {
    final records = await _repository.claimReadyCommands(now: _clock.now());
    return records.map((r) => r.toCommand()).toList();
  }

  Future<_GuardDecision> _guardExecution() async {
    final connected = await _connectivity.checkConnected();
    if (!connected) {
      return _GuardDecision.offline;
    }
    final wifiOnly = _isWifiOnlyEnabled?.call() ?? false;
    if (wifiOnly && !_connectivity.isOnWifi) {
      return _GuardDecision.wifiOnlyBlocked;
    }
    return _GuardDecision.ok;
  }

  Future<List<_CommandOutcome>> _executeUploadBatch(
    List<OutboxCommand> uploads,
  ) async {
    final outcomes = <_CommandOutcome>[];
    final step = maxConcurrentUploads < 1 ? 1 : maxConcurrentUploads;
    for (var i = 0; i < uploads.length; i += step) {
      final chunk = uploads.sublist(i, min(i + step, uploads.length));
      final chunkResults = await Future.wait(chunk.map(_executeSingleCommand));
      outcomes.addAll(chunkResults);
    }
    return outcomes;
  }

  Future<_CommandOutcome> _executeSingleCommand(OutboxCommand command) async {
    final effects = OutboxSideEffects(
      markEvidenceState: _repository.updateEvidenceState,
      markDraftSent: ({
        required String draftId,
        required SubmittedClaimReceipt receipt,
      }) async {
        await _repository.markDraftSent(
          draftId: draftId,
          serverClaimId: receipt.claimId,
          updatedAt: _clock.now(),
        );
        if (_onDraftSubmitted != null) {
          await _onDraftSubmitted(draftId: draftId, receipt: receipt);
        }
      },
      onEntitlementBlocked: _onEntitlementBlocked,
      onEvidenceAttached: _onEvidenceAttached,
      onAttachRejected: _onAttachRejected,
    );

    final result = await command.execute(_transport, effects);
    return result.when(
      ok: (_) async {
        await _repository.markDone(command.id);
        return _CommandOutcome.done;
      },
      err: (failure) => _handleFailure(command, failure),
    );
  }

  Future<_CommandOutcome> _handleFailure(
    OutboxCommand command,
    Failure failure,
  ) async {
    final nextAttempts = command.attempts + 1;
    final serialized = OutboxRetryPolicy.serializeFailure(failure);
    final retryable = OutboxRetryPolicy.isRetryable(failure);

    if (!retryable || nextAttempts >= OutboxRetryPolicy.maxAttempts) {
      await _repository.markFailed(
        command.id,
        attempts: nextAttempts,
        lastError: serialized,
      );
      return _CommandOutcome.failed;
    }

    final delay = OutboxRetryPolicy.computeDelay(
      nextAttempts,
      random: _random,
    );
    final nextAt = _clock.now().add(delay);
    await _repository.scheduleRetry(
      command.id,
      attempts: nextAttempts,
      nextAttemptAt: nextAt,
      lastError: serialized,
    );
    return _CommandOutcome.retried;
  }
}

enum _GuardDecision { ok, offline, wifiOnlyBlocked }

enum _CommandOutcome { done, retried, failed }
