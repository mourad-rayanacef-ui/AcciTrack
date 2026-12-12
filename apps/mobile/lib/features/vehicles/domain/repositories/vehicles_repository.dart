import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';

abstract interface class VehiclesRepository {
  Stream<List<Vehicle>> watchVehicles({String? ownerUid});
  Future<Result<List<Vehicle>>> getVehicles({String? ownerUid});
  Future<Result<Vehicle?>> getPrimaryVehicle({String? ownerUid});
  Future<Result<Vehicle>> getVehicleById(String id);
  Future<Result<Vehicle>> saveVehicle(Vehicle vehicle);
  Future<Result<void>> deleteVehicle(String id);
}
