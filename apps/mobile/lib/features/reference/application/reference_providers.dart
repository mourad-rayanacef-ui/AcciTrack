import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/cache/kv_cache_store.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/database/database_providers.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/reference/data/repositories/fake_reference_repositories.dart';
import 'package:mobile/features/reference/data/repositories/firebase_reference_repositories.dart';
import 'package:mobile/features/reference/domain/entities/branch.dart';
import 'package:mobile/features/reference/domain/entities/insurer.dart';
import 'package:mobile/features/reference/domain/entities/plan.dart';
import 'package:mobile/features/reference/domain/repositories/reference_repositories.dart';

final kvCacheStoreProvider = Provider<KvCacheStore>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DriftKvCacheStore(db);
});

final insurersRepositoryProvider = Provider<InsurersRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useFakes) {
    return FakeInsurersRepository();
  }
  return FirebaseInsurersRepository(
    firestore: FirebaseFirestore.instance,
    database: ref.watch(appDatabaseProvider),
  );
});

final branchesRepositoryProvider = Provider<BranchesRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useFakes) {
    return FakeBranchesRepository();
  }
  return FirebaseBranchesRepository(
    firestore: FirebaseFirestore.instance,
    database: ref.watch(appDatabaseProvider),
  );
});

final plansRepositoryProvider = Provider<PlansRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useFakes) {
    return FakePlansRepository();
  }
  return FirebasePlansRepository(
    firestore: FirebaseFirestore.instance,
    kvCacheStore: ref.watch(kvCacheStoreProvider),
  );
});

final insurersProvider = FutureProvider<List<Insurer>>((ref) async {
  final repo = ref.watch(insurersRepositoryProvider);
  final result = await repo.getInsurers();
  return switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => throw Exception(failure.code),
  };
});

final branchesByInsurerProvider =
    FutureProvider.family<List<Branch>, String>((ref, insurerId) async {
  final repo = ref.watch(branchesRepositoryProvider);
  final result = await repo.getBranchesByInsurer(insurerId);
  return switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => throw Exception(failure.code),
  };
});

final plansProvider = FutureProvider<List<Plan>>((ref) async {
  final repo = ref.watch(plansRepositoryProvider);
  final result = await repo.getPlans();
  return switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => throw Exception(failure.code),
  };
});
