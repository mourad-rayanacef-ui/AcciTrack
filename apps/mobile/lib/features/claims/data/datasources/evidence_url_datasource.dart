import 'dart:typed_data';

import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:mobile/core/cache/evidence_image_cache.dart';
import 'package:mobile/core/dedupe/in_flight_deduper.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/core/utils/placeholder_image.dart';
import 'package:mobile/features/claims/domain/repositories/evidence_url_repository.dart';

final class FirebaseEvidenceUrlRepository implements EvidenceUrlRepository {
  FirebaseEvidenceUrlRepository({
    required InFlightDeduper deduper,
    FirebaseFunctions? functions,
    String emulatorHost = const String.fromEnvironment(
      'EMULATOR_HOST',
      defaultValue: '127.0.0.1',
    ),
    Clock clock = const SystemClock(),
  })  : _deduper = deduper,
        _functions = functions,
        _emulatorHost = emulatorHost,
        _clock = clock;

  static const String _region = 'africa-south1';
  static const int maxBatchSize = 20;

  final InFlightDeduper _deduper;
  final FirebaseFunctions? _functions;
  final String _emulatorHost;
  final Clock _clock;

  FirebaseFunctions get _effectiveFunctions =>
      _functions ?? FirebaseFunctions.instanceFor(region: _region);

  @override
  Future<Result<Map<String, EvidenceSignedUrlEntry>>> getEvidenceUrls({
    required String claimId,
    required List<String> evidenceIds,
  }) async {
    final sortedUnique = evidenceIds.toSet().toList()..sort();
    if (sortedUnique.isEmpty) {
      return const Ok(<String, EvidenceSignedUrlEntry>{});
    }

    final dedupeKey = 'evidence_urls:$claimId:${sortedUnique.join(',')}';
    return _deduper.run(dedupeKey, () async {
      try {
        final merged = <String, EvidenceSignedUrlEntry>{};
        final callable = _effectiveFunctions.httpsCallable('getEvidenceUrls');

        for (var i = 0; i < sortedUnique.length; i += maxBatchSize) {
          final end = (i + maxBatchSize).clamp(0, sortedUnique.length);
          final chunk = sortedUnique.sublist(i, end);
          final response = await callable.call<dynamic>(<String, dynamic>{
            'claimId': claimId,
            'evidenceIds': chunk,
          });
          final rawData = response.data;
          if (rawData is! Map || rawData['urls'] is! Map) {
            continue;
          }
          final urlsMap = Map<dynamic, dynamic>.from(rawData['urls'] as Map);
          for (final entry in urlsMap.entries) {
            final value = entry.value;
            if (value is! Map) continue;
            final rawUrl = value['url']?.toString() ?? '';
            final rawThumb = value['thumbUrl']?.toString() ?? rawUrl;
            final expiresAt =
                DateTime.tryParse(value['expiresAt']?.toString() ?? '') ??
                    _clock.now().add(const Duration(minutes: 10));
            merged[entry.key.toString()] = EvidenceSignedUrlEntry(
              url: _normalizeEmulatorUrl(rawUrl),
              thumbUrl: _normalizeEmulatorUrl(rawThumb),
              expiresAt: expiresAt,
            );
          }
        }
        return Ok(Map<String, EvidenceSignedUrlEntry>.unmodifiable(merged));
      } on FirebaseFunctionsException catch (e) {
        return Err(
          switch (e.code) {
            'unauthenticated' => const UnauthenticatedFailure(),
            'permission-denied' => const PermissionFailure(),
            'not-found' => const NotFoundFailure(),
            'resource-exhausted' =>
              RateLimitedFailure(const Duration(seconds: 60), cause: e),
            'unavailable' => NetworkFailure(cause: e),
            _ => UnknownFailure(message: e.message, cause: e),
          },
        );
      } catch (e) {
        return Err(UnknownFailure(cause: e));
      }
    });
  }

  String _normalizeEmulatorUrl(String url) {
    if (_emulatorHost.isNotEmpty &&
        _emulatorHost != '127.0.0.1' &&
        url.startsWith('http://localhost:9199/')) {
      return url.replaceFirst(
        'http://localhost:9199/',
        'http://$_emulatorHost:9199/',
      );
    }
    return url;
  }
}

final class FakeEvidenceUrlRepository implements EvidenceUrlRepository {
  FakeEvidenceUrlRepository({
    required SeedData seedData,
    required EvidenceImageCache cache,
    Clock clock = const SystemClock(),
  })  : _seedData = seedData,
        _cache = cache,
        _clock = clock;

  final SeedData _seedData;
  final EvidenceImageCache _cache;
  final Clock _clock;

  @override
  Future<Result<Map<String, EvidenceSignedUrlEntry>>> getEvidenceUrls({
    required String claimId,
    required List<String> evidenceIds,
  }) async {
    final expiresAt = _clock.now().add(const Duration(minutes: 10));
    final out = <String, EvidenceSignedUrlEntry>{};

    for (final id in evidenceIds) {
      final bytes = _bytesForSeedId(id);
      await _cache.putBytes(id, bytes, thumb: true);
      await _cache.putBytes(id, bytes);
      out[id] = EvidenceSignedUrlEntry(
        url: 'fake://evidence/$id.webp',
        thumbUrl: 'fake://evidence/${id}_thumb.webp',
        expiresAt: expiresAt,
      );
    }
    return Ok(out);
  }

  Uint8List _bytesForSeedId(String id) {
    for (final key in _seedData.evidenceRegistry.keys) {
      final item = _seedData.evidenceRegistry.spawn(key);
      if (item.id == id && item.imageBytes != null) {
        return item.imageBytes!;
      }
    }
    return PlaceholderImageGenerator.createSolidPng(width: 120, height: 90);
  }
}
