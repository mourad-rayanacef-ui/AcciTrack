import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:mobile/core/cache/cache_policy.dart';
import 'package:mobile/core/cache/kv_cache_store.dart';
import 'package:mobile/core/dedupe/in_flight_deduper.dart';
import 'package:mobile/core/error/error_mapper.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mobile/features/claims/domain/repositories/form_schema_repository.dart';

typedef AssetSchemaLoader = Future<String> Function(String assetPath);

final class CachedFormSchemaRepository implements FormSchemaRepository {
  CachedFormSchemaRepository({
    required KvCacheStore kvCache,
    required InFlightDeduper deduper,
    FirebaseFirestore? firestore,
    AssetSchemaLoader? assetLoader,
    this.bundledAssetPath = 'assets/forms/claim_form.v1.json',
  })  : _firestore = firestore,
        _kvCache = kvCache,
        _deduper = deduper,
        _hasCustomAssetLoader = assetLoader != null,
        _assetLoader = assetLoader ??
            ((path) => rootBundle.loadString(path, cache: false));

  final FirebaseFirestore? _firestore;
  final KvCacheStore _kvCache;
  final InFlightDeduper _deduper;
  final bool _hasCustomAssetLoader;
  final AssetSchemaLoader _assetLoader;
  final String bundledAssetPath;

  static final Map<String, ClaimFormSchema> _defaultBundledCache = {};

  String _latestCacheKey(String schemaId) => 'form_schema:$schemaId:latest';
  String _versionCacheKey(String schemaId, int version) =>
      'form_schema:$schemaId:v$version';

  @override
  Future<Result<ClaimFormSchema>> getLatestSchema({
    String schemaId = 'claim_default',
  }) {
    return _deduper.run('schema:latest:$schemaId', () async {

      final remote = await _fetchLatestFromRemote(schemaId);
      if (remote != null) {
        final encoded = jsonEncode(remote.rawJson);
        await _kvCache.put(
          _latestCacheKey(schemaId),
          encoded,
          CachePolicy.formSchema,
        );
        await _kvCache.put(
          _versionCacheKey(schemaId, remote.version),
          encoded,
          CachePolicy.formSchema,
        );
        return Ok(remote);
      }

      final cachedRaw = await _kvCache.get(
        _latestCacheKey(schemaId),
        allowStale: true,
      );
      if (cachedRaw != null) {
        try {
          final decoded = jsonDecode(cachedRaw) as Map<String, dynamic>;
          return Ok(ClaimFormSchema.fromJson(decoded));
        } catch (_) {}
      }

      return _loadBundledAsset();
    });
  }

  @override
  Future<Result<ClaimFormSchema>> getSchemaVersion({
    required String schemaId,
    required int version,
  }) {
    return _deduper.run('schema:$schemaId:v$version', () async {

      final cachedRaw = await _kvCache.get(
        _versionCacheKey(schemaId, version),
        allowStale: true,
      );
      if (cachedRaw != null) {
        try {
          final decoded = jsonDecode(cachedRaw) as Map<String, dynamic>;
          return Ok(ClaimFormSchema.fromJson(decoded));
        } catch (_) {}
      }

      final remote = await _fetchVersionFromRemote(schemaId, version);
      if (remote != null) {
        await _kvCache.put(
          _versionCacheKey(schemaId, version),
          jsonEncode(remote.rawJson),
          CachePolicy.formSchema,
        );
        return Ok(remote);
      }

      final bundled = await _loadBundledAsset();
      return bundled;
    });
  }

  Future<ClaimFormSchema?> _fetchLatestFromRemote(String schemaId) async {
    final fs = _firestore;
    if (fs == null) return null;
    try {
      final metaSnap = await fs.collection('formSchemas').doc(schemaId).get();
      final meta = metaSnap.data();
      if (!metaSnap.exists || meta == null) return null;
      final currentVersion = (meta['currentVersion'] as num?)?.toInt();
      if (currentVersion == null || currentVersion <= 0) return null;
      return await _fetchVersionFromRemote(schemaId, currentVersion);
    } catch (_) {
      return null;
    }
  }

  Future<ClaimFormSchema?> _fetchVersionFromRemote(
    String schemaId,
    int version,
  ) async {
    final fs = _firestore;
    if (fs == null) return null;
    try {
      final verSnap = await fs
          .collection('formSchemas')
          .doc(schemaId)
          .collection('versions')
          .doc('$version')
          .get();
      final data = verSnap.data();
      if (!verSnap.exists || data == null) return null;
      final normalized = _normalizeFirestoreMap(data);
      final schema = ClaimFormSchema.fromJson(normalized);
      if (schema.sections.isEmpty) return null;
      return schema;
    } catch (_) {
      return null;
    }
  }

  Future<Result<ClaimFormSchema>> _loadBundledAsset() async {
    if (!_hasCustomAssetLoader) {
      final cached = _defaultBundledCache[bundledAssetPath];
      if (cached != null) return Ok(cached);
    }
    try {
      final jsonStr = await _assetLoader(bundledAssetPath);
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      final parsed = ClaimFormSchema.fromJson(decoded);
      if (!_hasCustomAssetLoader) {
        _defaultBundledCache[bundledAssetPath] = parsed;
      }
      return Ok(parsed);
    } catch (e) {
      return Err(ErrorMapper.fromException(e));
    }
  }

  static Map<String, dynamic> _normalizeFirestoreMap(
    Map<String, dynamic> raw,
  ) {
    final out = <String, dynamic>{};
    for (final entry in raw.entries) {
      out[entry.key] = _normalizeValue(entry.value);
    }
    return out;
  }

  static Object? _normalizeValue(Object? v) {
    if (v is Timestamp) return v.toDate().toUtc().toIso8601String();
    if (v is Map) {
      return {
        for (final e in v.entries) e.key.toString(): _normalizeValue(e.value),
      };
    }
    if (v is List) return [for (final item in v) _normalizeValue(item)];
    return v;
  }
}
