import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:drift/drift.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mobile/core/connectivity/connectivity_service.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';
import 'package:mobile/features/vehicles/domain/repositories/vehicles_repository.dart';
import 'package:mobile/features/vehicles/domain/validators/vehicle_validators.dart';

class DriftFirestoreVehiclesRepository implements VehiclesRepository {
  DriftFirestoreVehiclesRepository({
    required AppDatabase db,
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
    FirebaseAuth? auth,
    ConnectivityService? connectivity,
    bool enableRemoteSync = true,
  })  : _db = db,
        _enableRemoteSync = enableRemoteSync,
        _firestore =
            firestore ?? (enableRemoteSync ? FirebaseFirestore.instance : null),
        _functions = functions ??
            (enableRemoteSync
                ? FirebaseFunctions.instanceFor(region: 'africa-south1')
                : null),
        _auth = auth ?? (enableRemoteSync ? FirebaseAuth.instance : null),
        _connectivity = connectivity;

  final AppDatabase _db;
  final bool _enableRemoteSync;
  final FirebaseFirestore? _firestore;
  final FirebaseFunctions? _functions;
  final FirebaseAuth? _auth;
  final ConnectivityService? _connectivity;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _syncSubscription;

  String? get _currentUid => _auth?.currentUser?.uid;

  void startSync([String? uid]) {
    if (!_enableRemoteSync) return;
    final firestore = _firestore;
    if (firestore == null) return;
    final targetUid = uid ?? _currentUid;
    if (targetUid == null || targetUid.isEmpty) return;

    _syncSubscription?.cancel();
    _syncSubscription = firestore
        .collection('vehicles')
        .where('ownerUid', isEqualTo: targetUid)
        .snapshots()
        .listen(
      (snapshot) async {
        for (final change in snapshot.docChanges) {
          final doc = change.doc;
          if (change.type == DocumentChangeType.removed) {
            await (_db.delete(_db.vehicleTable)
                  ..where((t) => t.id.equals(doc.id)))
                .go();
          } else {
            final data = doc.data();
            if (data != null) {
              final insurerId = data['insurerId'] as String? ?? 'ins_atlas';
              final insurerName = data['insurerName'] as String?;
              await _ensureInsurerExists(insurerId, insurerName);
              final entry = _mapFirestoreToCompanion(doc.id, targetUid, data);
              await _db.into(_db.vehicleTable).insertOnConflictUpdate(entry);
            }
          }
        }
      },
      onError: (_) {

      },
    );
  }

  Future<void> _ensureInsurerExists(
    String insurerId, [
    String? insurerName,
  ]) async {
    final exists = await (_db.select(_db.insurerTable)
          ..where((t) => t.id.equals(insurerId)))
        .getSingleOrNull();
    if (exists == null) {
      final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      await _db.into(_db.insurerTable).insertOnConflictUpdate(
            InsurerEntry(
              id: insurerId,
              name: (insurerName != null && insurerName.isNotEmpty)
                  ? insurerName
                  : insurerId,
              declarationDeadlineDays: 7,
              fetchedAt: nowSec,
            ),
          );
    }
  }

  Future<void> seedLocalDemoIfEmpty(String uid) async {
    if (uid.isEmpty) return;
    final existing = await (_db.select(_db.vehicleTable)
          ..where((t) => t.ownerUid.equals(uid))
          ..limit(1))
        .getSingleOrNull();
    if (existing != null) return;

    await _ensureInsurerExists('ins_atlas', 'SAA Assurance');
    final now = DateTime.now();
    await _db.into(_db.vehicleTable).insertOnConflictUpdate(
          _mapVehicleToCompanion(
            Vehicle(
              id: 'veh_demo_01',
              ownerUid: uid,
              plate: '12345 116 16',
              make: 'Toyota',
              model: 'Corolla',
              year: 2022,
              insurerId: 'ins_atlas',
              insurerName: 'SAA Assurance',
              policyNumber: 'POL-2026-00421',
              policyExpiry: now.add(const Duration(days: 240)),
              verificationStatus: VehicleVerificationStatus.verified,
              isPrimary: true,
              createdAt: now,
              updatedAt: now,
            ),
          ),
        );
  }

  void stopSync() {
    _syncSubscription?.cancel();
    _syncSubscription = null;
  }

  @override
  Stream<List<Vehicle>> watchVehicles({String? ownerUid}) {
    final uid = ownerUid ?? _currentUid ?? '';
    final query = _db.select(_db.vehicleTable).join([
      leftOuterJoin(
        _db.insurerTable,
        _db.insurerTable.id.equalsExp(_db.vehicleTable.insurerId),
      ),
    ])
      ..where(_db.vehicleTable.ownerUid.equals(uid))
      ..orderBy([
        OrderingTerm(
          expression: _db.vehicleTable.isPrimary,
          mode: OrderingMode.desc,
        ),
        OrderingTerm(
          expression: _db.vehicleTable.updatedAt,
          mode: OrderingMode.desc,
        ),
      ]);

    return query.watch().map(
          (rows) => List.unmodifiable([
            for (final row in rows)
              _mapEntryToVehicle(
                row.readTable(_db.vehicleTable),
                row.readTableOrNull(_db.insurerTable)?.name,
              ),
          ]),
        );
  }

  @override
  Future<Result<List<Vehicle>>> getVehicles({String? ownerUid}) async {
    try {
      final uid = ownerUid ?? _currentUid ?? '';

      final query = _db.select(_db.vehicleTable).join([
        leftOuterJoin(
          _db.insurerTable,
          _db.insurerTable.id.equalsExp(_db.vehicleTable.insurerId),
        ),
      ])
        ..where(_db.vehicleTable.ownerUid.equals(uid))
        ..orderBy([
          OrderingTerm(
            expression: _db.vehicleTable.isPrimary,
            mode: OrderingMode.desc,
          ),
          OrderingTerm(
            expression: _db.vehicleTable.updatedAt,
            mode: OrderingMode.desc,
          ),
        ]);

      final rows = await query.get();
      final vehicles = rows.map((row) {
        final entry = row.readTable(_db.vehicleTable);
        final insurer = row.readTableOrNull(_db.insurerTable);
        return _mapEntryToVehicle(entry, insurer?.name);
      }).toList();

      return Ok(vehicles);
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<Vehicle?>> getPrimaryVehicle({String? ownerUid}) async {
    try {
      final uid = ownerUid ?? _currentUid ?? '';
      final query = _db.select(_db.vehicleTable).join([
        leftOuterJoin(
          _db.insurerTable,
          _db.insurerTable.id.equalsExp(_db.vehicleTable.insurerId),
        ),
      ])
        ..where(
          _db.vehicleTable.ownerUid.equals(uid) &
              _db.vehicleTable.isPrimary.equals(1),
        )
        ..limit(1);

      final row = await query.getSingleOrNull();
      if (row == null) return const Ok(null);

      final entry = row.readTable(_db.vehicleTable);
      final insurer = row.readTableOrNull(_db.insurerTable);
      return Ok(_mapEntryToVehicle(entry, insurer?.name));
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<Vehicle>> getVehicleById(String id) async {
    try {
      final query = _db.select(_db.vehicleTable).join([
        leftOuterJoin(
          _db.insurerTable,
          _db.insurerTable.id.equalsExp(_db.vehicleTable.insurerId),
        ),
      ])
        ..where(_db.vehicleTable.id.equals(id))
        ..limit(1);

      final row = await query.getSingleOrNull();
      if (row == null) {
        return const Err(
          NotFoundFailure(),
        );
      }

      final entry = row.readTable(_db.vehicleTable);
      final insurer = row.readTableOrNull(_db.insurerTable);
      return Ok(_mapEntryToVehicle(entry, insurer?.name));
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<Vehicle>> saveVehicle(Vehicle vehicle) async {
    try {
      final currentAuthUid = _auth?.currentUser?.uid;
      final uid = (vehicle.ownerUid.isNotEmpty &&
              vehicle.ownerUid != 'usr_driver_01')
          ? vehicle.ownerUid
          : ((currentAuthUid != null && currentAuthUid.isNotEmpty)
              ? currentAuthUid
              : (vehicle.ownerUid.isNotEmpty
                  ? vehicle.ownerUid
                  : 'usr_driver_01'));
      final normalizedPlate = VehicleValidators.normalizePlate(vehicle.plate);

      final updatedVehicle = vehicle.copyWith(
        ownerUid: uid,
        plate: normalizedPlate,
        updatedAt: DateTime.now(),
      );

      await _ensureInsurerExists(
        updatedVehicle.insurerId,
        updatedVehicle.insurerName,
      );

      final companion = _mapVehicleToCompanion(updatedVehicle);
      await _db.into(_db.vehicleTable).insertOnConflictUpdate(companion);

      if (updatedVehicle.isPrimary) {

        await (_db.update(_db.vehicleTable)
              ..where(
                (t) =>
                    t.ownerUid.equals(uid) &
                    t.id.isNotValue(updatedVehicle.id),
              ))
            .write(const VehicleTableCompanion(isPrimary: Value(0)));
      }

      final firestore = _firestore;
      if (_enableRemoteSync && firestore != null) {
        final isOnline = _connectivity?.isConnected ?? true;
        if (isOnline) {
          try {
            await firestore
                .collection('vehicles')
                .doc(updatedVehicle.id)
                .set(
              _mapVehicleToFirestore(updatedVehicle),
              SetOptions(merge: true),
            );
          } catch (_) {
            await _enqueueOutboxSave(updatedVehicle);
          }
        } else {
          await _enqueueOutboxSave(updatedVehicle);
        }
      }

      return Ok(updatedVehicle);
    } catch (e) {
      return Err(DatabaseFailure(cause: e));
    }
  }

  @override
  Future<Result<void>> deleteVehicle(String id) async {
    if (!_enableRemoteSync || _functions == null || _firestore == null) {
      try {
        await (_db.delete(_db.vehicleTable)..where((t) => t.id.equals(id)))
            .go();
        return const Ok(null);
      } catch (e) {
        return Err(DatabaseFailure(cause: e));
      }
    }

    final isOnline = _connectivity?.isConnected ?? true;
    if (!isOnline) {
      return const Err(
        NetworkFailure(
          cause: 'Cannot delete vehicle while offline. Server verification '
              'is required to ensure no open claims reference this vehicle.',
        ),
      );
    }

    try {
      final callable = _functions.httpsCallable('deleteVehicle');
      await callable.call<dynamic>({'vehicleId': id});

      await (_db.delete(_db.vehicleTable)..where((t) => t.id.equals(id))).go();

      await _firestore.collection('vehicles').doc(id).delete();

      return const Ok(null);
    } on FirebaseFunctionsException catch (e) {
      return Err(
        UnknownFailure(
          message: e.message ?? 'Vehicle cannot be deleted',
          cause: e,
        ),
      );
    } catch (e) {
      return Err(NetworkFailure(cause: e));
    }
  }

  Future<void> _enqueueOutboxSave(Vehicle vehicle) async {
    final nowEpoch = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final payload = jsonEncode(_mapVehicleToJson(vehicle));
    await _db.into(_db.outboxTable).insertOnConflictUpdate(
          OutboxTableCompanion.insert(
            id: 'veh_save_${vehicle.id}_$nowEpoch',
            type: 'save_vehicle',
            payloadJson: payload,
            state: 'pending',
            nextAttemptAt: nowEpoch,
            idempotencyKey: 'save_vehicle_${vehicle.id}_'
                '${vehicle.updatedAt.millisecondsSinceEpoch}',
            createdAt: nowEpoch,
          ),
        );
  }

  static Map<String, dynamic> _mapVehicleToJson(Vehicle vehicle) {
    return {
      'id': vehicle.id,
      'ownerUid': vehicle.ownerUid,
      'plate': vehicle.plate,
      'plateKey': vehicle.plate,
      'make': vehicle.make,
      'model': vehicle.model,
      'year': vehicle.year,
      'color': vehicle.color,
      'vin': vehicle.vin,
      'insurerId': vehicle.insurerId,
      'policyNumber': vehicle.policyNumber,
      'policyExpiry': vehicle.policyExpiry.toIso8601String(),
      'isPrimary': vehicle.isPrimary,
      'policyVerification': {
        'status': vehicle.verificationStatus.name,
      },
      'createdAt': vehicle.createdAt.toIso8601String(),
      'updatedAt': vehicle.updatedAt.toIso8601String(),
    };
  }

  static Vehicle _mapEntryToVehicle(VehicleEntry entry, String? insurerName) {
    return Vehicle(
      id: entry.id,
      ownerUid: entry.ownerUid,
      plate: entry.plate,
      make: entry.make,
      model: entry.model,
      year: entry.year,
      insurerId: entry.insurerId,
      insurerName: insurerName ?? entry.insurerId,
      policyNumber: entry.policyNumber,
      policyExpiry: DateTime.fromMillisecondsSinceEpoch(
        entry.policyExpiry * 1000,
      ),
      verificationStatus: switch (entry.verificationStatus) {
        'verified' => VehicleVerificationStatus.verified,
        'rejected' => VehicleVerificationStatus.rejected,
        _ => VehicleVerificationStatus.unverified,
      },
      isPrimary: entry.isPrimary == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        entry.updatedAt * 1000,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        entry.updatedAt * 1000,
      ),
    );
  }

  static VehicleTableCompanion _mapVehicleToCompanion(Vehicle vehicle) {
    return VehicleTableCompanion.insert(
      id: vehicle.id,
      ownerUid: vehicle.ownerUid,
      plate: vehicle.plate,
      make: vehicle.make,
      model: vehicle.model,
      year: vehicle.year,
      insurerId: vehicle.insurerId,
      policyNumber: vehicle.policyNumber,
      policyExpiry: vehicle.policyExpiry.millisecondsSinceEpoch ~/ 1000,
      verificationStatus: vehicle.verificationStatus.name,
      isPrimary: Value(vehicle.isPrimary ? 1 : 0),
      updatedAt: vehicle.updatedAt.millisecondsSinceEpoch ~/ 1000,
    );
  }

  static VehicleTableCompanion _mapFirestoreToCompanion(
    String id,
    String ownerUid,
    Map<String, dynamic> data,
  ) {
    final policyExpiryTimestamp = data['policyExpiry'] as Timestamp?;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final policyExpirySeconds = policyExpiryTimestamp != null
        ? policyExpiryTimestamp.seconds
        : ((nowMs + 365 * 86400000) ~/ 1000);

    final updatedAtTimestamp = data['updatedAt'] as Timestamp?;
    final updatedAtSeconds = updatedAtTimestamp != null
        ? updatedAtTimestamp.seconds
        : (DateTime.now().millisecondsSinceEpoch ~/ 1000);

    final verificationMap = data['policyVerification'] as Map<String, dynamic>?;
    final verificationStatus =
        verificationMap?['status'] as String? ?? 'unverified';

    return VehicleTableCompanion.insert(
      id: id,
      ownerUid: ownerUid,
      plate: data['plate'] as String? ?? '',
      make: data['make'] as String? ?? '',
      model: data['model'] as String? ?? '',
      year: (data['year'] as num?)?.toInt() ?? 2020,
      insurerId: data['insurerId'] as String? ?? '',
      policyNumber: data['policyNumber'] as String? ?? '',
      policyExpiry: policyExpirySeconds,
      verificationStatus: verificationStatus,
      isPrimary: Value(data['isPrimary'] == true ? 1 : 0),
      updatedAt: updatedAtSeconds,
    );
  }

  static Map<String, dynamic> _mapVehicleToFirestore(Vehicle vehicle) {
    return {
      'id': vehicle.id,
      'ownerUid': vehicle.ownerUid,
      'plate': vehicle.plate,
      'plateKey': vehicle.plate,
      'make': vehicle.make,
      'model': vehicle.model,
      'year': vehicle.year,
      'color': vehicle.color,
      'vin': vehicle.vin,
      'insurerId': vehicle.insurerId,
      'policyNumber': vehicle.policyNumber,
      'policyExpiry': Timestamp.fromDate(vehicle.policyExpiry),
      'isPrimary': vehicle.isPrimary,
      'policyVerification': {
        'status': vehicle.verificationStatus.name,
      },
      'createdAt': Timestamp.fromDate(vehicle.createdAt),
      'updatedAt': Timestamp.fromDate(vehicle.updatedAt),
    };
  }
}
