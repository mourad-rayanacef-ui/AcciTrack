import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/features/vehicles/data/repositories/fake_vehicles_repository.dart';

void main() {
  group('FakeVehiclesRepository', () {
    late SeedData seedData;
    late FakeVehiclesRepository repo;

    setUp(() {
      seedData = SeedData();
      repo = FakeVehiclesRepository(seedData);
    });

    test('getVehicles returns all seeded vehicles', () async {
      final res = await repo.getVehicles();
      expect(res.isOk, isTrue);
      final vehicles = res.valueOrNull!;
      expect(vehicles.length, 2);
      expect(vehicles.any((v) => v.plate == '12345 116 16'), isTrue);
      expect(vehicles.any((v) => v.plate == '04567-119-16'), isTrue);
    });

    test('getPrimaryVehicle returns the primary vehicle', () async {
      final res = await repo.getPrimaryVehicle();
      expect(res.isOk, isTrue);
      final primary = res.valueOrNull;
      expect(primary, isNotNull);
      expect(primary!.isPrimary, isTrue);
      expect(primary.plate, '12345 116 16');
    });

    test('getVehicleById returns matching vehicle or error', () async {
      final found = await repo.getVehicleById('veh_01');
      expect(found.isOk, isTrue);
      expect(found.valueOrNull!.id, 'veh_01');

      final missing = await repo.getVehicleById('veh_non_existing');
      expect(missing.isErr, isTrue);
    });

    test('saveVehicle adds or updates vehicle', () async {
      final v1 = (await repo.getVehicleById('veh_01')).valueOrNull!;
      final updated = v1.copyWith(color: 'Blue Metallic');
      await repo.saveVehicle(updated);

      final reFetched = (await repo.getVehicleById('veh_01')).valueOrNull!;
      expect(reFetched.color, 'Blue Metallic');
    });

    test('deleteVehicle removes vehicle', () async {
      await repo.deleteVehicle('veh_02');
      final res = await repo.getVehicles();
      expect(res.valueOrNull!.length, 1);
    });
  });
}
