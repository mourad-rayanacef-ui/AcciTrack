import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:mobile/core/cache/cache_policy.dart';
import 'package:mobile/core/dedupe/in_flight_deduper.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final class EvidenceImageCache {
  EvidenceImageCache({
    Future<Directory> Function()? rootDirProvider,
    Clock clock = const SystemClock(),
    InFlightDeduper? deduper,
    Future<Uint8List> Function(String url)? httpFetcher,
    this.maxBytes = defaultMaxBytes,
    this.ttl = CachePolicy.evidenceImages,
  })  : _rootDirProvider = rootDirProvider ?? getTemporaryDirectory,
        _clock = clock,
        _deduper = deduper ?? InFlightDeduper(),
        _httpFetcher = httpFetcher ?? _defaultHttpFetch;

  static const int defaultMaxBytes = 150 * 1024 * 1024;
  static const String _subDir = 'cache/evidence';
  static const String _indexFileName = 'index.json';

  final Future<Directory> Function() _rootDirProvider;
  final Clock _clock;
  final InFlightDeduper _deduper;
  final Future<Uint8List> Function(String url) _httpFetcher;
  final int maxBytes;
  final Duration ttl;

  Map<String, _CacheEntryMeta>? _index;
  Directory? _cacheDir;

  Future<Directory> _ensureDir() async {
    if (_cacheDir != null) return _cacheDir!;
    Directory root;
    try {
      root = await _rootDirProvider().timeout(
        const Duration(milliseconds: 500),
        onTimeout: () => Directory.systemTemp,
      );
    } catch (_) {
      root = Directory.systemTemp;
    }
    final dir = Directory(p.join(root.path, _subDir));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    _cacheDir = dir;
    return dir;
  }

  String _cacheKey(String evidenceId, {required bool thumb}) {
    final safeId = evidenceId.replaceAll(RegExp('[^A-Za-z0-9._-]'), '_');
    return thumb ? '${safeId}_thumb' : safeId;
  }

  String _fileName(String key) => '$key.webp';

  Future<Map<String, _CacheEntryMeta>> _loadIndex() async {
    if (_index != null) return _index!;
    final dir = await _ensureDir();
    final indexFile = File(p.join(dir.path, _indexFileName));
    final map = <String, _CacheEntryMeta>{};
    if (indexFile.existsSync()) {
      try {
        final raw = jsonDecode(indexFile.readAsStringSync());
        if (raw is Map) {
          for (final entry in raw.entries) {
            if (entry.value is Map) {
              map[entry.key.toString()] = _CacheEntryMeta.fromJson(
                Map<String, dynamic>.from(entry.value as Map),
              );
            }
          }
        }
      } catch (_) {}
    }
    _index = map;
    return map;
  }

  Future<void> _saveIndex() async {
    final dir = await _ensureDir();
    final index = _index ?? const <String, _CacheEntryMeta>{};
    final encoded = jsonEncode(
      index.map((k, v) => MapEntry(k, v.toJson())),
    );
    final indexFile = File(p.join(dir.path, _indexFileName));
    indexFile.writeAsStringSync(encoded, flush: true);
  }

  Future<File?> getFile(String evidenceId, {bool thumb = false}) async {
    final dir = await _ensureDir();
    final index = await _loadIndex();
    final key = _cacheKey(evidenceId, thumb: thumb);
    final file = File(p.join(dir.path, _fileName(key)));

    if (!file.existsSync()) {
      index.remove(key);
      return null;
    }

    final nowMs = _clock.now().millisecondsSinceEpoch;
    final meta = index[key];
    if (meta != null && nowMs - meta.fetchedAtMs > ttl.inMilliseconds) {
      try {
        file.deleteSync();
      } catch (_) {}
      index.remove(key);
      await _saveIndex();
      return null;
    }

    index[key] = _CacheEntryMeta(
      fetchedAtMs: meta?.fetchedAtMs ?? nowMs,
      lastAccessedAtMs: nowMs,
      sizeBytes: meta?.sizeBytes ?? file.lengthSync(),
    );
    await _saveIndex();
    return file;
  }

  Future<File> putBytes(
    String evidenceId,
    Uint8List bytes, {
    bool thumb = false,
  }) async {
    final dir = await _ensureDir();
    final index = await _loadIndex();
    final key = _cacheKey(evidenceId, thumb: thumb);
    final file = File(p.join(dir.path, _fileName(key)));

    file.writeAsBytesSync(bytes, flush: true);
    final nowMs = _clock.now().millisecondsSinceEpoch;
    index[key] = _CacheEntryMeta(
      fetchedAtMs: nowMs,
      lastAccessedAtMs: nowMs,
      sizeBytes: bytes.length,
    );

    await _evictIfNeeded(dir, index);
    await _saveIndex();
    return file;
  }

  Future<File?> getOrFetch(
    String evidenceId, {
    required String url,
    bool thumb = false,
  }) async {
    final cached = await getFile(evidenceId, thumb: thumb);
    if (cached != null) return cached;
    if (url.isEmpty) return null;

    final key = _cacheKey(evidenceId, thumb: thumb);
    return _deduper.run<File?>('ev_img:$key', () async {
      final recheck = await getFile(evidenceId, thumb: thumb);
      if (recheck != null) return recheck;
      final bytes = await _httpFetcher(url);
      if (bytes.isEmpty) return null;
      return putBytes(evidenceId, bytes, thumb: thumb);
    });
  }

  Future<void> _evictIfNeeded(
    Directory dir,
    Map<String, _CacheEntryMeta> index,
  ) async {
    var total = 0;
    for (final entry in index.values) {
      total += entry.sizeBytes;
    }
    if (total <= maxBytes) return;

    final sortedKeys = index.keys.toList()
      ..sort(
        (a, b) =>
            index[a]!.lastAccessedAtMs.compareTo(index[b]!.lastAccessedAtMs),
      );

    for (final key in sortedKeys) {
      if (total <= maxBytes) break;
      final meta = index.remove(key);
      if (meta != null) {
        total -= meta.sizeBytes;
      }
      final f = File(p.join(dir.path, _fileName(key)));
      if (f.existsSync()) {
        try {
          await f.delete();
        } catch (_) {}
      }
    }
  }

  Future<void> clear() async {
    final dir = await _ensureDir();
    _index = <String, _CacheEntryMeta>{};
    if (dir.existsSync()) {
      await for (final entity in dir.list()) {
        try {
          await entity.delete(recursive: true);
        } catch (_) {}
      }
    }
  }

  static Future<Uint8List> _defaultHttpFetch(String url) async {
    final client = HttpClient();
    try {
      final req = await client.getUrl(Uri.parse(url));
      final resp = await req.close();
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw HttpException('HTTP ${resp.statusCode}', uri: Uri.parse(url));
      }
      final builder = BytesBuilder(copy: false);
      await for (final chunk in resp) {
        builder.add(chunk);
      }
      return builder.takeBytes();
    } finally {
      client.close(force: true);
    }
  }
}

final class _CacheEntryMeta {
  const _CacheEntryMeta({
    required this.fetchedAtMs,
    required this.lastAccessedAtMs,
    required this.sizeBytes,
  });

  factory _CacheEntryMeta.fromJson(Map<String, dynamic> json) {
    return _CacheEntryMeta(
      fetchedAtMs: (json['fetchedAtMs'] as num?)?.toInt() ?? 0,
      lastAccessedAtMs: (json['lastAccessedAtMs'] as num?)?.toInt() ?? 0,
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
    );
  }

  final int fetchedAtMs;
  final int lastAccessedAtMs;
  final int sizeBytes;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'fetchedAtMs': fetchedAtMs,
        'lastAccessedAtMs': lastAccessedAtMs,
        'sizeBytes': sizeBytes,
      };
}
