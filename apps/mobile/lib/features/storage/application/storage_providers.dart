import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/bootstrap.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/domain/entities/evidence_link.dart';
import 'package:mobile/features/storage/domain/entities/stored_evidence_record.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';

const int defaultStorageRetentionDays = 30;

const int retentionWarningStartDay = 25;

final storageFilterProvider = StateProvider<EvidenceType?>((ref) => null);

final storageVehicleFilterProvider = StateProvider<String?>((ref) => null);

class EvidenceItemWithUsage extends Equatable {
  const EvidenceItemWithUsage({
    required this.item,
    required this.isUsed,
    required this.links,
    this.daysLeft,
    this.vehicle,
  });

  final EvidenceItem item;
  final bool isUsed;
  final List<EvidenceLink> links;
  final int? daysLeft;
  final Vehicle? vehicle;

  @override
  List<Object?> get props => [item, isUsed, links, daysLeft, vehicle];
}

int _resolveRetentionDays(Ref ref) {
  final rc = ref.watch(remoteConfigProvider);
  final configured = rc.storageRetentionDays;
  return configured > 0 ? configured : defaultStorageRetentionDays;
}

EvidenceItemWithUsage _mapRecordToUi(
  StoredEvidenceRecord record, {
  required DateTime now,
  required int retentionDays,
  required Map<String, Vehicle> vehicleById,
}) {
  final item = record.item;
  final isUsed = record.isUsed;
  final ageDays = now.difference(item.createdAt).inDays;
  final remainingDays = (retentionDays - ageDays).clamp(1, retentionDays);
  final warningThreshold = (retentionDays - retentionWarningStartDay).clamp(
    1,
    retentionDays,
  );
  final daysLeft = (!isUsed && ageDays >= retentionWarningStartDay) ||
          (!isUsed && remainingDays <= warningThreshold)
      ? remainingDays
      : null;

  return EvidenceItemWithUsage(
    item: item,
    isUsed: isUsed,
    links: record.links,
    daysLeft: daysLeft,
    vehicle: item.vehicleId != null ? vehicleById[item.vehicleId] : null,
  );
}

final storageVehiclesProvider = FutureProvider<List<Vehicle>>((ref) async {
  final vehiclesRepo = ref.watch(vehiclesRepositoryProvider);
  final result = await vehiclesRepo.getVehicles();
  return result.valueOrNull ?? const [];
});

final storageItemsWithUsageProvider =
    StreamProvider<List<EvidenceItemWithUsage>>((ref) async* {
  final storageRepo = ref.watch(storageRepositoryProvider);
  final filter = ref.watch(storageFilterProvider);
  final vehicleFilter = ref.watch(storageVehicleFilterProvider);
  final clock = ref.watch(clockProvider);
  final retentionDays = _resolveRetentionDays(ref);
  final vehicles = await ref.watch(storageVehiclesProvider.future);
  final vehicleById = {for (final v in vehicles) v.id: v};

  yield* storageRepo
      .watchEvidenceItems(type: filter, vehicleId: vehicleFilter)
      .map(
        (records) => List.unmodifiable([
          for (final rec in records)
            _mapRecordToUi(
              rec,
              now: clock.now(),
              retentionDays: retentionDays,
              vehicleById: vehicleById,
            ),
        ]),
      );
});

final storageItemsByTypeProvider =
    StreamProvider.family<List<EvidenceItemWithUsage>, EvidenceType?>(
        (ref, type) async* {
  final storageRepo = ref.watch(storageRepositoryProvider);
  final clock = ref.watch(clockProvider);
  final retentionDays = _resolveRetentionDays(ref);
  final vehicles = await ref.watch(storageVehiclesProvider.future);
  final vehicleById = {for (final v in vehicles) v.id: v};

  yield* storageRepo.watchEvidenceItems(type: type).map(
        (records) => List.unmodifiable([
          for (final rec in records)
            _mapRecordToUi(
              rec,
              now: clock.now(),
              retentionDays: retentionDays,
              vehicleById: vehicleById,
            ),
        ]),
      );
});

final allStorageItemsWithUsageProvider =
    StreamProvider<List<EvidenceItemWithUsage>>((ref) {
  return ref.watch(storageItemsByTypeProvider(null).stream);
});

final storageItemDetailProvider =
    FutureProvider.family<EvidenceItemWithUsage?, String>((ref, id) async {
  final storageRepo = ref.watch(storageRepositoryProvider);
  final clock = ref.watch(clockProvider);
  final retentionDays = _resolveRetentionDays(ref);

  final recordRes = await storageRepo.getEvidenceRecordById(id);
  final record = switch (recordRes) {
    Ok(:final value) => value,
    Err() => null,
  };
  if (record == null) return null;

  final vehicles = await ref.watch(storageVehiclesProvider.future);
  final vehicleById = {for (final v in vehicles) v.id: v};

  return _mapRecordToUi(
    record,
    now: clock.now(),
    retentionDays: retentionDays,
    vehicleById: vehicleById,
  );
});
