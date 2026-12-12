import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/cache/evidence_image_cache.dart';
import 'package:mobile/core/dedupe/in_flight_deduper.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/core/utils/placeholder_image.dart';
import 'package:mobile/features/claims/application/claims_providers.dart';
import 'package:mobile/features/claims/domain/repositories/evidence_url_repository.dart';

class _MutableClock implements Clock {
  _MutableClock(this._now);
  DateTime _now;

  void advance(Duration d) => _now = _now.add(d);

  @override
  DateTime now() => _now;
}

class _CountingUrlRepo implements EvidenceUrlRepository {
  int callCount = 0;
  List<String> lastRequestedIds = const [];

  @override
  Future<Result<Map<String, EvidenceSignedUrlEntry>>> getEvidenceUrls({
    required String claimId,
    required List<String> evidenceIds,
  }) async {
    callCount += 1;
    lastRequestedIds = List.of(evidenceIds);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final expires = DateTime.utc(2026, 12, 6, 12, 10);
    return Ok({
      for (final id in evidenceIds)
        id: EvidenceSignedUrlEntry(
          url: 'https://example.com/$id.webp',
          thumbUrl: 'https://example.com/${id}_thumb.webp',
          expiresAt: expires,
        ),
    });
  }
}

void main() {
  group('EvidenceImageCache & batched URL loading (S7.2)', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('accitrack_ev_cache_');
    });

    tearDown(() async {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('stores under cache/evidence/<id>.webp & survives expired URL',
        () async {
      final clock = _MutableClock(DateTime.utc(2026, 12, 6, 12));
      var fetchCalls = 0;
      final sampleBytes = PlaceholderImageGenerator.createSolidPng(
        width: 40,
        height: 40,
      );

      final cache = EvidenceImageCache(
        rootDirProvider: () async => tempDir,
        clock: clock,
        deduper: InFlightDeduper(),
        httpFetcher: (_) async {
          fetchCalls += 1;
          return sampleBytes;
        },
      );

      final first = await cache.getOrFetch(
        'ev_1',
        url: 'https://signed.example/ev_1.webp?Expires=10min',
      );
      expect(first, isNotNull);
      expect(first!.path.replaceAll(r'\', '/'), endsWith('cache/evidence/ev_1.webp'));
      expect(fetchCalls, 1);

      // Advance 1 hour (signed URL long expired) -> still served from disk.
      clock.advance(const Duration(hours: 1));
      final second = await cache.getOrFetch(
        'ev_1',
        url: '',
      );
      expect(second, isNotNull);
      expect(second!.existsSync(), isTrue);
      expect(fetchCalls, 1);
    });

    test('evicts least-recently-used entries over byte cap and expires at 7d',
        () async {
      final clock = _MutableClock(DateTime.utc(2026, 12, 6, 12));
      final cache = EvidenceImageCache(
        rootDirProvider: () async => tempDir,
        clock: clock,
        maxBytes: 100,
      );

      await cache.putBytes('ev_a', Uint8List(45));
      clock.advance(const Duration(seconds: 1));
      await cache.putBytes('ev_b', Uint8List(45));
      clock.advance(const Duration(seconds: 1));

      // Touch ev_a so ev_b becomes LRU.
      expect(await cache.getFile('ev_a'), isNotNull);
      clock.advance(const Duration(seconds: 1));

      // Adding ev_c (45 bytes -> total 135 > 100) evicts ev_b.
      await cache.putBytes('ev_c', Uint8List(45));
      expect(await cache.getFile('ev_b'), isNull);
      expect(await cache.getFile('ev_a'), isNotNull);
      expect(await cache.getFile('ev_c'), isNotNull);

      // Advance past 7 days -> expired and pruned on read.
      clock.advance(const Duration(days: 8));
      expect(await cache.getFile('ev_a'), isNull);
    });

    test('claimEvidenceUrlsProvider batches IDs in one call per screen',
        () async {
      final repo = _CountingUrlRepo();
      final container = ProviderContainer(
        overrides: [
          evidenceUrlRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(
        claimEvidenceUrlsProvider(
          (
            claimId: 'clm_1',
            idsKey: 'ev_1,ev_2,ev_3',
          ),
        ).future,
      );

      expect(repo.callCount, 1);
      expect(repo.lastRequestedIds, ['ev_1', 'ev_2', 'ev_3']);
      expect(result.keys, containsAll(['ev_1', 'ev_2', 'ev_3']));
    });
  });
}
