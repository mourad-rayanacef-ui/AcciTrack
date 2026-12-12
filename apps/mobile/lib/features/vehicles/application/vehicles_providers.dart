import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';

class FailureException implements Exception {
  const FailureException(this.failure);
  final Failure failure;

  @override
  String toString() => failure.code;
}

class VehiclesController extends AsyncNotifier<List<Vehicle>> {
  @override
  Future<List<Vehicle>> build() async {
    final repo = ref.watch(vehiclesRepositoryProvider);
    final result = await repo.getVehicles();
    return switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw FailureException(failure),
    };
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(vehiclesRepositoryProvider);
      final result = await repo.getVehicles();
      return switch (result) {
        Ok(:final value) => value,
        Err(:final failure) => throw FailureException(failure),
      };
    });
  }

  Future<Result<Vehicle>> saveVehicle(Vehicle vehicle) async {
    final repo = ref.read(vehiclesRepositoryProvider);
    final result = await repo.saveVehicle(vehicle);
    if (result.isOk) {
      if (vehicle.isPrimary) {
        await _enforceSinglePrimary(vehicle.id);
      }
      await refresh();
    }
    return result;
  }

  Future<Result<void>> setPrimary(String id) async {
    await _enforceSinglePrimary(id);
    await refresh();
    return const Ok(null);
  }

  Future<void> _enforceSinglePrimary(String primaryId) async {
    final repo = ref.read(vehiclesRepositoryProvider);
    final currentList = state.valueOrNull ?? [];
    for (final v in currentList) {
      final shouldBePrimary = v.id == primaryId;
      if (v.isPrimary != shouldBePrimary) {
        await repo.saveVehicle(v.copyWith(isPrimary: shouldBePrimary));
      }
    }
  }

  Future<Result<void>> deleteVehicle(String id) async {
    final repo = ref.read(vehiclesRepositoryProvider);
    final result = await repo.deleteVehicle(id);
    if (result.isOk) {
      await refresh();
    }
    return result;
  }
}

final vehiclesControllerProvider =
    AsyncNotifierProvider<VehiclesController, List<Vehicle>>(
  VehiclesController.new,
);

final vehicleByIdProvider = Provider.family<Vehicle?, String>((ref, id) {
  final vehicles = ref.watch(vehiclesControllerProvider).valueOrNull ?? [];
  return vehicles.where((v) => v.id == id).firstOrNull;
});
