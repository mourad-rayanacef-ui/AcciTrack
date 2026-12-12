import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:mobile/core/cache/cache_policy.dart';
import 'package:mobile/core/cache/cached_repository.dart';
import 'package:mobile/core/cache/kv_cache_store.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/reference/domain/entities/branch.dart';
import 'package:mobile/features/reference/domain/entities/insurer.dart';
import 'package:mobile/features/reference/domain/entities/plan.dart';
import 'package:mobile/features/reference/domain/repositories/reference_repositories.dart';

class FirebaseInsurersRepository implements InsurersRepository {
  FirebaseInsurersRepository({
    required FirebaseFirestore firestore,
    required AppDatabase database,
    Clock? clock,
  })  : _firestore = firestore,
        _db = database,
        _clock = clock ?? const SystemClock();

  final FirebaseFirestore _firestore;
  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<Result<List<Insurer>>> getInsurers() async {
    final localRows = await _db.select(_db.insurerTable).get();
    final nowSec = _clock.now().millisecondsSinceEpoch ~/ 1000;

    final isFresh = localRows.isNotEmpty &&
        localRows.every(
          (row) =>
              (nowSec - row.fetchedAt) < CachePolicy.referenceData.inSeconds,
        );

    if (isFresh) {
      return Ok(localRows.map(_mapRowToEntity).toList());
    }

    try {
      final snap = await _firestore
          .collection('insurers')
          .where('active', isEqualTo: true)
          .get();

      final insurers = snap.docs.map((doc) {
        final data = doc.data();
        return Insurer(
          id: doc.id,
          name: data['name'] as String? ?? '',
          supportPhone: data['supportPhone'] as String?,
          declarationDeadlineDays:
              data['declarationDeadlineDays'] as int? ?? 7,
        );
      }).toList();

      for (final ins in insurers) {
        await _db.into(_db.insurerTable).insertOnConflictUpdate(
              InsurerTableCompanion.insert(
                id: ins.id,
                name: ins.name,
                supportPhone: Value(ins.supportPhone),
                declarationDeadlineDays: Value(ins.declarationDeadlineDays),
                fetchedAt: nowSec,
              ),
            );
      }

      return Ok(insurers);
    } catch (e) {
      if (localRows.isNotEmpty) {
        return Ok(localRows.map(_mapRowToEntity).toList());
      }
      return const Err(NetworkFailure());
    }
  }

  @override
  Future<Result<Insurer?>> getInsurerById(String id) async {
    final all = await getInsurers();
    return switch (all) {
      Ok(:final value) => Ok(value.where((i) => i.id == id).firstOrNull),
      Err(:final failure) => Err(failure),
    };
  }

  Insurer _mapRowToEntity(InsurerEntry row) => Insurer(
        id: row.id,
        name: row.name,
        supportPhone: row.supportPhone,
        declarationDeadlineDays: row.declarationDeadlineDays,
      );
}

class FirebaseBranchesRepository implements BranchesRepository {
  FirebaseBranchesRepository({
    required FirebaseFirestore firestore,
    required AppDatabase database,
    Clock? clock,
  })  : _firestore = firestore,
        _db = database,
        _clock = clock ?? const SystemClock();

  final FirebaseFirestore _firestore;
  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<Result<List<Branch>>> getBranchesByInsurer(String insurerId) async {
    final query = _db.select(_db.branchTable)
      ..where((t) => t.insurerId.equals(insurerId));
    final localRows = await query.get();
    final nowSec = _clock.now().millisecondsSinceEpoch ~/ 1000;

    final isFresh = localRows.isNotEmpty &&
        localRows.every(
          (row) =>
              (nowSec - row.fetchedAt) < CachePolicy.referenceData.inSeconds,
        );

    if (isFresh) {
      return Ok(localRows.map(_mapRowToEntity).toList());
    }

    try {
      final snap = await _firestore
          .collection('branches')
          .where('insurerId', isEqualTo: insurerId)
          .where('active', isEqualTo: true)
          .get();

      final branches = snap.docs.map((doc) {
        final data = doc.data();
        return Branch(
          id: doc.id,
          insurerId: data['insurerId'] as String? ?? insurerId,
          name: data['name'] as String? ?? '',
          address: data['address'] as String?,
          wilayaCode: data['wilayaCode'] as int?,
          lat: (data['lat'] as num?)?.toDouble(),
          lng: (data['lng'] as num?)?.toDouble(),
          phone: data['phone'] as String?,
          hoursText: data['hoursText'] as String?,
        );
      }).toList();

      for (final br in branches) {
        await _db.into(_db.branchTable).insertOnConflictUpdate(
              BranchTableCompanion.insert(
                id: br.id,
                insurerId: br.insurerId,
                name: br.name,
                address: Value(br.address),
                wilayaCode: Value(br.wilayaCode),
                lat: Value(br.lat),
                lng: Value(br.lng),
                phone: Value(br.phone),
                hoursText: Value(br.hoursText),
                fetchedAt: nowSec,
              ),
            );
      }

      return Ok(branches);
    } catch (e) {
      if (localRows.isNotEmpty) {
        return Ok(localRows.map(_mapRowToEntity).toList());
      }
      return const Err(NetworkFailure());
    }
  }

  @override
  Future<Result<List<Branch>>> getAllBranches() async {
    final localRows = await _db.select(_db.branchTable).get();
    if (localRows.isNotEmpty) {
      return Ok(localRows.map(_mapRowToEntity).toList());
    }
    return const Ok([]);
  }

  Branch _mapRowToEntity(BranchEntry row) => Branch(
        id: row.id,
        insurerId: row.insurerId,
        name: row.name,
        address: row.address,
        wilayaCode: row.wilayaCode,
        lat: row.lat,
        lng: row.lng,
        phone: row.phone,
        hoursText: row.hoursText,
      );
}

class FirebasePlansRepository implements PlansRepository {
  FirebasePlansRepository({
    required FirebaseFirestore firestore,
    required KvCacheStore kvCacheStore,
  })  : _firestore = firestore,
        _cachedRepo = CachedRepository<String, List<Plan>>(
          cacheKeyPrefix: 'plans_cache',
          serializer: (list) =>
              jsonEncode(list.map((p) => p.toJson()).toList()),
          deserializer: (str) {
            final raw = jsonDecode(str) as List;
            return raw
                .map((m) => Plan.fromJson(m as Map<String, dynamic>))
                .toList();
          },
          ttl: CachePolicy.plans,
          kvCacheStore: kvCacheStore,
        );

  final FirebaseFirestore _firestore;
  final CachedRepository<String, List<Plan>> _cachedRepo;

  @override
  Future<Result<List<Plan>>> getPlans() async {
    return _cachedRepo.get(
      'all',
      fetcher: (_) async {
        try {
          final snap = await _firestore
              .collection('plans')
              .where('active', isEqualTo: true)
              .get();

          final plans = snap.docs.map((doc) {
            final data = doc.data();
            return Plan(
              id: doc.id,
              name: data['name'] as String? ?? '',
              tier: data['tier'] as String? ?? '',
              features:
                  (data['features'] as List?)?.cast<String>() ?? const [],
              limits:
                  (data['limits'] as Map?)?.cast<String, dynamic>() ?? const {},
              pricesDzd:
                  (data['pricesDzd'] as Map?)?.cast<String, dynamic>() ??
                      const {},
              active: data['active'] as bool? ?? true,
            );
          }).toList();

          return Ok(plans);
        } catch (_) {
          return const Err(NetworkFailure());
        }
      },
    );
  }

  @override
  Future<Result<Plan?>> getPlanById(String id) async {
    final all = await getPlans();
    return switch (all) {
      Ok(:final value) => Ok(value.where((p) => p.id == id).firstOrNull),
      Err(:final failure) => Err(failure),
    };
  }
}
