import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/cache/kv_cache_store.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/database/database_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/events/app_event_bus.dart';
import 'package:mobile/core/outbox/drift_outbox_repository.dart';
import 'package:mobile/core/outbox/fake_command_transport.dart';
import 'package:mobile/core/outbox/fake_outbox_repository.dart';
import 'package:mobile/core/outbox/firebase_command_transport.dart';
import 'package:mobile/core/outbox/outbox_command.dart';
import 'package:mobile/core/outbox/outbox_repository.dart';
import 'package:mobile/core/outbox/outbox_worker.dart';
import 'package:mobile/core/outbox/workmanager_dispatcher.dart';

final outboxWifiOnlyProvider = StateProvider<bool>((ref) => false);

final submissionReceiptsProvider =
    StateProvider<Map<String, SubmittedClaimReceipt>>((ref) => const {});

String submissionReceiptCacheKey(String draftId) =>
    'submission_receipt:$draftId';

final kvCacheStoreProvider = Provider<KvCacheStore?>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useFakes) return null;
  final db = ref.watch(appDatabaseProvider);
  final clock = ref.watch(clockProvider);
  return DriftKvCacheStore(db, clock: clock);
});

final outboxRepositoryProvider = Provider<OutboxRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useFakes) {
    final repo = FakeOutboxRepository();
    ref.onDispose(repo.dispose);
    return repo;
  }
  final db = ref.watch(appDatabaseProvider);
  return DriftOutboxRepository(db: db);
});

final commandTransportProvider = Provider<CommandTransport>((ref) {
  final env = ref.watch(appEnvProvider);
  final clock = ref.watch(clockProvider);
  if (env.useFakes) {
    return FakeCommandTransport(clock: clock);
  }
  final db = ref.watch(appDatabaseProvider);
  return FirebaseCommandTransport(db: db);
});

final outboxSchedulerProvider = Provider<OutboxScheduler>((ref) {
  final env = ref.watch(appEnvProvider);
  return OutboxScheduler(flavor: env.currentFlavor);
});

final outboxWorkerProvider = Provider<OutboxWorker>((ref) {
  final repository = ref.watch(outboxRepositoryProvider);
  final transport = ref.watch(commandTransportProvider);
  final connectivity = ref.watch(connectivityServiceProvider);
  final clock = ref.watch(clockProvider);
  final logger = ref.watch(loggerProvider);
  final kvCache = ref.watch(kvCacheStoreProvider);
  final eventBus = ref.watch(eventBusProvider);

  return OutboxWorker(
    repository: repository,
    transport: transport,
    connectivity: connectivity,
    clock: clock,
    logger: logger,
    isWifiOnlyEnabled: () => ref.read(outboxWifiOnlyProvider),
    onEvidenceAttached: ({
      required String claimId,
      required List<String> evidenceIds,
    }) async {
      eventBus.fire(
        EvidenceAttachedEvent(claimId: claimId, evidenceIds: evidenceIds),
      );
    },
    onAttachRejected: ({
      required String claimId,
      required List<String> evidenceIds,
      required Failure failure,
    }) async {
      eventBus.fire(
        EvidenceAttachRejectedEvent(
          claimId: claimId,
          evidenceIds: evidenceIds,
          failure: failure,
        ),
      );
    },
    onDraftSubmitted: ({
      required String draftId,
      required SubmittedClaimReceipt receipt,
    }) async {
      final current = Map<String, SubmittedClaimReceipt>.from(
        ref.read(submissionReceiptsProvider),
      );
      current[draftId] = receipt;
      ref.read(submissionReceiptsProvider.notifier).state = Map.unmodifiable(
        current,
      );
      if (kvCache != null) {
        try {
          await kvCache.put(
            submissionReceiptCacheKey(draftId),
            jsonEncode(receipt.toJson()),
            const Duration(days: 30),
          );
        } catch (_) {}
      }
    },
  );
});
