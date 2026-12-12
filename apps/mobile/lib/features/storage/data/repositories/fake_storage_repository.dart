import 'dart:async';

import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/core/utils/uuid.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/domain/entities/evidence_link.dart';
import 'package:mobile/features/storage/domain/entities/stored_evidence_record.dart';
import 'package:mobile/features/storage/domain/repositories/storage_repository.dart';

final class FakeStorageRepository implements StorageRepository {
  FakeStorageRepository(
    this._seedData, {
    Clock clock = const SystemClock(),
  }) : _clock = clock {
    for (final key in _seedData.evidenceRegistry.keys) {
      _items.add(_seedData.evidenceRegistry.spawn(key));
    }
    _links.addAll(_seedData.evidenceLinks);
  }

  final SeedData _seedData;
  final Clock _clock;
  final List<EvidenceItem> _items = [];
  final List<EvidenceLink> _links = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Stream<List<StoredEvidenceRecord>> watchEvidenceItems({
    EvidenceType? type,
    String? vehicleId,
  }) async* {
    yield _buildRecords(type: type, vehicleId: vehicleId);
    await for (final _ in _changes.stream) {
      yield _buildRecords(type: type, vehicleId: vehicleId);
    }
  }

  List<StoredEvidenceRecord> _buildRecords({
    EvidenceType? type,
    String? vehicleId,
  }) {
    Iterable<EvidenceItem> filtered = _items;
    if (type != null) {
      filtered = filtered.where((item) => item.type == type);
    }
    if (vehicleId != null) {
      filtered = filtered.where((item) => item.vehicleId == vehicleId);
    }
    final sorted = filtered.toList()
      ..sort((a, b) => b.capturedAt.compareTo(a.capturedAt));

    return List.unmodifiable([
      for (final item in sorted)
        StoredEvidenceRecord(
          item: item,
          links: List.unmodifiable(
            _links.where((l) => l.evidenceId == item.id),
          ),
        ),
    ]);
  }

  @override
  Future<Result<StoredEvidenceRecord>> getEvidenceRecordById(String id) async {
    final match = _items.where((item) => item.id == id).firstOrNull;
    if (match == null) {
      return const Err(NotFoundFailure());
    }
    return Ok(
      StoredEvidenceRecord(
        item: match,
        links: List.unmodifiable(_links.where((l) => l.evidenceId == id)),
      ),
    );
  }

  @override
  Future<Result<List<EvidenceItem>>> getEvidenceItems({
    EvidenceType? type,
    String? vehicleId,
  }) async {
    Iterable<EvidenceItem> filtered = _items;
    if (type != null) {
      filtered = filtered.where((item) => item.type == type);
    }
    if (vehicleId != null) {
      filtered = filtered.where((item) => item.vehicleId == vehicleId);
    }
    return Ok(List.unmodifiable(filtered));
  }

  @override
  Future<Result<EvidenceItem>> getEvidenceItemById(String id) async {
    final match = _items.where((item) => item.id == id).firstOrNull;
    if (match != null) {
      return Ok(match);
    }
    return const Err(NotFoundFailure());
  }

  @override
  Future<Result<List<EvidenceLink>>> getEvidenceLinks(String evidenceId) async {
    final matches = _links.where((link) => link.evidenceId == evidenceId);
    return Ok(List.unmodifiable(matches));
  }

  @override
  Future<Result<EvidenceItem>> addEvidenceItem(EvidenceItem item) async {
    _items.insert(0, item);
    _changes.add(null);
    return Ok(item);
  }

  @override
  Future<Result<void>> linkEvidence({
    required String evidenceId,
    required String slotKey,
    String? draftId,
    String? claimId,
    bool addedLater = false,
  }) async {
    if (draftId == null && claimId == null) {
      return const Err(
        ValidationFailure({'link': 'draftId or claimId is required'}),
      );
    }
    final alreadyExists = _links.any(
      (l) =>
          l.evidenceId == evidenceId &&
          l.slotKey == slotKey &&
          l.draftId == draftId &&
          l.claimId == claimId,
    );
    if (!alreadyExists) {
      _links.add(
        EvidenceLink(
          id: generateUuidV4(),
          evidenceId: evidenceId,
          slotKey: slotKey,
          draftId: draftId,
          claimId: claimId,
          addedLater: addedLater,
          attachedAt: _clock.now(),
        ),
      );
      _changes.add(null);
    }
    return const Ok(null);
  }

  @override
  Future<Result<void>> unlinkEvidence({
    required String evidenceId,
    required String slotKey,
    String? draftId,
    String? claimId,
  }) async {
    _links.removeWhere(
      (l) =>
          l.evidenceId == evidenceId &&
          l.slotKey == slotKey &&
          l.draftId == draftId &&
          l.claimId == claimId,
    );
    _changes.add(null);
    return const Ok(null);
  }

  @override
  Future<Result<void>> deleteEvidenceItem(String id) async {
    _items.removeWhere((item) => item.id == id);
    _links.removeWhere((link) => link.evidenceId == id);
    _changes.add(null);
    return const Ok(null);
  }

  @override
  Future<Result<bool>> isEvidenceUsed(String evidenceId) async {
    final isUsed = _links.any((link) => link.evidenceId == evidenceId);
    return Ok(isUsed);
  }
}
