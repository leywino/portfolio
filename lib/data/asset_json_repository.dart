import 'dart:convert';
import 'dart:developer';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

/// Why content could not be loaded from its JSON source.
///
/// Callers use this to log precisely and to test failures by category; the
/// visitor-facing copy is owned by the view models, not by this layer.
enum ContentFailure {
  /// The asset (or the remote payload) could not be read at all.
  assetUnavailable,

  /// The payload was read but is not valid JSON.
  malformedJson,

  /// The JSON decoded, but its root was not a list of objects.
  invalidShape,
}

/// Thrown when portfolio content cannot be loaded.
class ContentLoadException implements Exception {
  const ContentLoadException(
    this.failure, {
    required this.source,
    this.cause,
    this.stackTrace,
  });

  /// Which class of failure happened.
  final ContentFailure failure;

  /// Asset path or URL that failed.
  final String source;

  /// Original error, kept for logging.
  final Object? cause;

  /// Original stack trace, kept for logging.
  final StackTrace? stackTrace;

  @override
  String toString() =>
      'ContentLoadException(${failure.name}) while loading $source'
      '${cause == null ? '' : ': $cause'}';
}

/// Loads a JSON array of typed entries from an asset, optionally preferring a
/// remote copy of the same payload.
///
/// Subclasses only provide [mapEntry]. Reading, optional remote fallback,
/// decoding, shape validation, caching and failure classification are shared,
/// so the projects and experience pages cannot drift apart again.
abstract class AssetJsonRepository<T> {
  AssetJsonRepository({
    AssetBundle? bundle,
    required this.assetPath,
    String? remoteUrl,
    http.Client? httpClient,
  })  : _bundle = bundle ?? rootBundle,
        _remoteUrl = remoteUrl,
        _httpClient = httpClient;

  final AssetBundle _bundle;

  /// Asset that holds the JSON array, e.g. `assets/data/projects.json`.
  final String assetPath;

  final String? _remoteUrl;
  final http.Client? _httpClient;

  /// Parsed entries per bundle and asset path. The bundle is used as the key
  /// itself (identity semantics), so an injected test bundle never shares
  /// results with the application bundle. Failures are never cached.
  static final Map<AssetBundle, Map<String, Object>> _cache =
      <AssetBundle, Map<String, Object>>{};

  /// Drops every cached parse result. Intended for tests and hot-reload tools.
  static void clearAllCaches() => _cache.clear();

  /// Drops the cached result for this repository's asset, so the next
  /// [fetchAll] re-reads the source.
  void invalidateCache() => _cache[_bundle]?.remove(assetPath);

  /// Converts one decoded JSON object into a typed entry.
  T mapEntry(Map<String, dynamic> json);

  /// Loads every entry, using the shared cache when it has a result.
  ///
  /// A malformed, missing or wrongly shaped source throws
  /// [ContentLoadException] instead of returning an empty list: only a
  /// genuinely empty JSON array produces an empty result.
  Future<List<T>> fetchAll() async {
    if (_remoteUrl == null) {
      final List<T>? cached = _cachedEntries();
      if (cached != null) return cached;
    }

    final String? remoteUrl = _remoteUrl;
    if (remoteUrl != null) {
      final List<T>? remote = await _fetchRemote(remoteUrl);
      if (remote != null && remote.isNotEmpty) return remote;
    }

    final List<T> entries = await _readAsset();
    if (_remoteUrl == null) {
      (_cache[_bundle] ??= <String, Object>{})[assetPath] = entries;
    }
    log(
      'AssetJsonRepository: loaded ${entries.length} entries from $assetPath',
      name: 'AssetJsonRepository',
    );
    return entries;
  }

  List<T>? _cachedEntries() {
    final Object? cached = _cache[_bundle]?[assetPath];
    return cached is List<T> ? cached : null;
  }

  Future<List<T>> _readAsset() async {
    final String source;
    try {
      source = await _bundle.loadString(assetPath);
    } catch (error, stackTrace) {
      log(
        'AssetJsonRepository: failed to read $assetPath',
        name: 'AssetJsonRepository',
        error: error,
        stackTrace: stackTrace,
      );
      throw ContentLoadException(
        ContentFailure.assetUnavailable,
        source: assetPath,
        cause: error,
        stackTrace: stackTrace,
      );
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (error, stackTrace) {
      log(
        'AssetJsonRepository: $assetPath is not valid JSON',
        name: 'AssetJsonRepository',
        error: error,
        stackTrace: stackTrace,
      );
      throw ContentLoadException(
        ContentFailure.malformedJson,
        source: assetPath,
        cause: error,
        stackTrace: stackTrace,
      );
    }

    return _mapEntries(decoded);
  }

  /// Best-effort remote copy. Any problem falls back to the bundled asset, so
  /// a stale or unreachable URL can never take the page down.
  Future<List<T>?> _fetchRemote(String url) async {
    final http.Client client = _httpClient ?? http.Client();
    try {
      final http.Response response = await client.get(Uri.parse(url));
      if (response.statusCode != 200) {
        log(
          'AssetJsonRepository: remote request for $url returned '
          '${response.statusCode}, falling back to $assetPath',
          name: 'AssetJsonRepository',
        );
        return null;
      }
      final List<T> entries = _mapEntries(jsonDecode(response.body));
      if (entries.isEmpty) {
        log(
          'AssetJsonRepository: remote content at $url is empty, falling back '
          'to $assetPath',
          name: 'AssetJsonRepository',
        );
        return null;
      }
      log(
        'AssetJsonRepository: loaded ${entries.length} entries from $url',
        name: 'AssetJsonRepository',
      );
      return entries;
    } catch (error, stackTrace) {
      log(
        'AssetJsonRepository: remote fetch of $url failed, falling back to '
        '$assetPath',
        name: 'AssetJsonRepository',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    } finally {
      // Only close clients this repository created; injected clients belong to
      // the caller.
      if (_httpClient == null) client.close();
    }
  }

  List<T> _mapEntries(dynamic decoded) {
    if (decoded is! List) {
      throw ContentLoadException(
        ContentFailure.invalidShape,
        source: assetPath,
        cause: 'Expected a JSON list, got ${decoded.runtimeType}',
      );
    }

    final List<T> result = <T>[];
    for (int index = 0; index < decoded.length; index++) {
      final dynamic item = decoded[index];
      if (item is! Map<String, dynamic>) {
        log(
          'AssetJsonRepository: skipping entry at index $index in $assetPath '
          '(unexpected type ${item.runtimeType})',
          name: 'AssetJsonRepository',
        );
        continue;
      }
      result.add(mapEntry(item));
    }
    return List<T>.unmodifiable(result);
  }
}
