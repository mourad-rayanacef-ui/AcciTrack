import 'dart:async';

import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';
import 'package:mobile/features/vehicles/domain/repositories/vehicles_repository.dart';

final class FakeVehiclesRepository implements VehiclesRepository {
  FakeVehiclesRepository(this._seedData) {
    _items.addAll(
      _seedData.vehicleRegistry.keys
          .map(_seedData.vehicleRegistry.spawn),
    );
  }

  final SeedData _seedData;
  final List<Vehicle> _items = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Stream<List<Vehicle>> watchVehicles({String? ownerUid}) async* {
    List<Vehicle> snapshot() => ownerUid == null
        ? List<Vehicle>.unmodifiable(_items)
        : List<Vehicle>.unmodifiable(
            _items.where((v) => v.ownerUid == ownerUid),
          );
    yield snapshot();
    await for (final _ in _changes.stream) {
      yield snapshot();
    }
  }

  @override
  Future<Result<List<Vehicle>>> getVehicles({String? ownerUid}) async {
    final list = ownerUid == null
        ? List<Vehicle>.unmodifiable(_items)
        : List<Vehicle>.unmodifiable(
            _items.where((v) => v.ownerUid == ownerUid),
          );
    return Ok(list);
  }

  @override
  Future<Result<Vehicle?>> getPrimaryVehicle({String? ownerUid}) async {
    final list = _items.where((v) => v.isPrimary);
    if (ownerUid != null) {
      final match = list.where((v) => v.ownerUid == ownerUid).firstOrNull;
      return Ok(match ?? _items.firstOrNull);
    }
    return Ok(list.firstOrNull ?? _items.firstOrNull);
  }

  @override
  Future<Result<Vehicle>> getVehicleById(String id) async {
    final match = _items.where((v) => v.id == id).firstOrNull;
    if (match != null) {
      return Ok(match);
    }
    return const Err(NotFoundFailure());
  }

  @override
  Future<Result<Vehicle>> saveVehicle(Vehicle vehicle) async {
    final index = _items.indexWhere((v) => v.id == vehicle.id);
    if (index >= 0) {
      _items[index] = vehicle;
    } else {
      _items.add(vehicle);
    }
    _changes.add(null);
    return Ok(vehicle);
  }

  @override
  Future<Result<void>> deleteVehicle(String id) async {
    _items.removeWhere((v) => v.id == id);
    _changes.add(null);
    return const Ok(null);
  }
}
