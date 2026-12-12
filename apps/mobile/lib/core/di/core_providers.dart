import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/bootstrap.dart';
import 'package:mobile/core/cache/evidence_image_cache.dart';
import 'package:mobile/core/cache/kv_cache_store.dart';
import 'package:mobile/core/cache/ttl_cache.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/database/database_providers.dart';
import 'package:mobile/core/dedupe/in_flight_deduper.dart';
import 'package:mobile/core/events/app_event_bus.dart';
import 'package:mobile/core/logging/app_logger.dart';
import 'package:mobile/core/notifications/deadline_notification_service.dart';
import 'package:mobile/core/notifications/push_gateway.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/claims/data/datasources/evidence_url_datasource.dart';
import 'package:mobile/features/claims/data/repositories/cached_form_schema_repository.dart';
import 'package:mobile/features/claims/data/repositories/drift_claim_draft_repository.dart';
import 'package:mobile/features/claims/data/repositories/fake_claim_draft_repository.dart';
import 'package:mobile/features/claims/data/repositories/fake_claims_repository.dart';
import 'package:mobile/features/claims/data/repositories/fake_form_schema_repository.dart';
import 'package:mobile/features/claims/data/repositories/hybrid_claims_repository.dart';
import 'package:mobile/features/claims/domain/repositories/claim_draft_repository.dart';
import 'package:mobile/features/claims/domain/repositories/claims_repository.dart';
import 'package:mobile/features/claims/domain/repositories/evidence_url_repository.dart';
import 'package:mobile/features/claims/domain/repositories/form_schema_repository.dart';
import 'package:mobile/features/notifications/data/repositories/fake_notifications_repository.dart';
import 'package:mobile/features/notifications/data/repositories/firebase_notifications_repository.dart';
import 'package:mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:mobile/features/storage/data/repositories/drift_evidence_repository.dart';
import 'package:mobile/features/storage/data/repositories/drift_scene_session_repository.dart';
import 'package:mobile/features/storage/data/repositories/fake_scene_session_repository.dart';
import 'package:mobile/features/storage/data/repositories/fake_storage_repository.dart';
import 'package:mobile/features/storage/data/services/drift_evidence_retention_service.dart';
import 'package:mobile/features/storage/domain/repositories/scene_session_repository.dart';
import 'package:mobile/features/storage/domain/repositories/storage_repository.dart';
import 'package:mobile/features/storage/domain/services/evidence_retention_service.dart';
import 'package:mobile/features/vehicles/data/repositories/drift_firestore_vehicles_repository.dart';
import 'package:mobile/features/vehicles/data/repositories/fake_vehicles_repository.dart';
import 'package:mobile/features/vehicles/domain/repositories/vehicles_repository.dart';

final clockProvider = Provider<Clock>((ref) => const SystemClock());

final loggerProvider = Provider<AppLogger>((ref) => const ConsoleAppLogger());

final inFlightDeduperProvider = Provider<InFlightDeduper>((ref) {
  return InFlightDeduper();
});

final evidenceImageCacheProvider = Provider<EvidenceImageCache>((ref) {
  final env = ref.watch(appEnvProvider);
  return EvidenceImageCache(
    rootDirProvider: env.isProto ? () async => Directory.systemTemp : null,
    clock: ref.watch(clockProvider),
    deduper: ref.watch(inFlightDeduperProvider),
  );
});

final evidenceUrlRepositoryProvider = Provider<EvidenceUrlRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  final cache = ref.watch(evidenceImageCacheProvider);
  final clock = ref.watch(clockProvider);
  if (env.useFakes) {
    return FakeEvidenceUrlRepository(
      seedData: ref.watch(seedDataProvider),
      cache: cache,
      clock: clock,
    );
  }
  return FirebaseEvidenceUrlRepository(
    deduper: ref.watch(inFlightDeduperProvider),
    clock: clock,
  );
});

final ttlCacheProvider = Provider<TtlCache<String, Object?>>((ref) {
  final clock = ref.watch(clockProvider);
  return TtlCache<String, Object?>(clock: clock);
});

final eventBusProvider = Provider<AppEventBus>((ref) {
  final bus = AppEventBus();
  ref.onDispose(bus.dispose);
  return bus;
});

final seedDataProvider = Provider<SeedData>((ref) {
  return SeedData(clock: ref.watch(clockProvider));
});

final vehiclesRepositoryProvider = Provider<VehiclesRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.isProto) {
    final seed = ref.watch(seedDataProvider);
    return FakeVehiclesRepository(seed);
  }
  final db = ref.watch(appDatabaseProvider);
  final connectivity = ref.watch(connectivityServiceProvider);
  final uid = ref.watch(sessionProvider.select((s) => s.uid));
  final repo = DriftFirestoreVehiclesRepository(
    db: db,
    connectivity: connectivity,
    enableRemoteSync: env.useFirebaseBackend,
  );
  if (env.useFirebaseBackend) {
    if (uid.isNotEmpty) {
      repo.startSync(uid);
    } else {
      repo.startSync();
    }
  } else if (uid.isNotEmpty) {
    unawaited(repo.seedLocalDemoIfEmpty(uid));
  }
  ref.onDispose(repo.stopSync);
  return repo;
});

final claimsRepositoryProvider = Provider<ClaimsRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useFakes) {
    final seed = ref.watch(seedDataProvider);
    return FakeClaimsRepository(seed);
  }
  final db = ref.watch(appDatabaseProvider);
  final clock = ref.watch(clockProvider);
  final uid = ref.watch(sessionProvider.select((s) => s.uid));
  FirebaseFirestore? firestore;
  try {
    firestore = FirebaseFirestore.instance;
  } catch (_) {}
  return HybridClaimsRepository(
    db: db,
    kvCache: DriftKvCacheStore(db, clock: clock),
    ownerUid: uid.trim().isNotEmpty ? uid : 'usr_driver_01',
    firestore: firestore,
    clock: clock,
  );
});

final claimDraftRepositoryProvider = Provider<ClaimDraftRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  final clock = ref.watch(clockProvider);
  if (env.isProto) {
    final repo = FakeClaimDraftRepository(clock: clock);
    ref.onDispose(repo.dispose);
    return repo;
  }
  final db = ref.watch(appDatabaseProvider);
  return DriftClaimDraftRepository(db: db, clock: clock);
});

final formSchemaRepositoryProvider = Provider<FormSchemaRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useFakes) {
    return FakeFormSchemaRepository();
  }
  final db = ref.watch(appDatabaseProvider);
  final clock = ref.watch(clockProvider);
  FirebaseFirestore? firestore;
  try {
    firestore = FirebaseFirestore.instance;
  } catch (_) {}
  return CachedFormSchemaRepository(
    firestore: firestore,
    kvCache: DriftKvCacheStore(db, clock: clock),
    deduper: ref.watch(inFlightDeduperProvider),
  );
});

final storageRepositoryProvider = Provider<StorageRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  final clock = ref.watch(clockProvider);
  if (env.isProto) {
    final seed = ref.watch(seedDataProvider);
    return FakeStorageRepository(seed, clock: clock);
  }
  final db = ref.watch(appDatabaseProvider);
  final ownerUid = ref.watch(sessionProvider.select((s) => s.uid));
  return DriftEvidenceRepository(
    db: db,
    ownerUid: ownerUid,
    clock: clock,
  );
});

final sceneSessionRepositoryProvider = Provider<SceneSessionRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  final clock = ref.watch(clockProvider);
  if (env.isProto) {
    return FakeSceneSessionRepository(clock: clock);
  }
  return DriftSceneSessionRepository(
    db: ref.watch(appDatabaseProvider),
    clock: clock,
  );
});

final notificationsRepositoryProvider =
    Provider<NotificationsRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useFakes) {
    final seed = ref.watch(seedDataProvider);
    return FakeNotificationsRepository(seed);
  }
  final uid = ref.watch(sessionProvider.select((s) => s.uid));
  final clock = ref.watch(clockProvider);
  FirebaseFirestore? firestore;
  try {
    firestore = FirebaseFirestore.instance;
  } catch (_) {}
  return FirebaseNotificationsRepository(
    uid: uid,
    firestore: firestore,
    clock: clock,
  );
});

final evidenceRetentionServiceProvider =
    Provider<EvidenceRetentionService>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.isProto) {
    return const NoopEvidenceRetentionService();
  }
  final db = ref.watch(appDatabaseProvider);
  final ownerUid = ref.watch(sessionProvider.select((s) => s.uid));
  final remoteConfig = ref.watch(remoteConfigProvider);
  final clock = ref.watch(clockProvider);
  return DriftEvidenceRetentionService(
    db: db,
    ownerUid: ownerUid,
    remoteConfig: remoteConfig,
    clock: clock,
  );
});

final deadlineNotificationServiceProvider =
    Provider<DeadlineNotificationService>((ref) {
  final env = ref.watch(appEnvProvider);
  final clock = ref.watch(clockProvider);
  if (env.isProto) {
    return FakeDeadlineNotificationService(clock: clock);
  }
  return LocalDeadlineNotificationService(clock: clock);
});

final pushGatewayProvider = Provider<PushGateway>((ref) {
  final env = ref.watch(appEnvProvider);
  final logger = ref.watch(loggerProvider);
  final PushGateway gateway;
  if (env.useFakes) {
    gateway = FakePushGateway();
  } else if (env.isDev) {
    gateway = LocalPushGateway(logger: logger);
  } else {

    gateway = FcmPushGateway(logger: logger);
  }
  ref.onDispose(gateway.dispose);
  return gateway;
});
