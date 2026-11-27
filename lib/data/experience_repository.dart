import 'dart:convert';
import 'dart:developer';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:personal_portfolio/model/experience_model.dart';

class ExperienceRepository {
  ExperienceRepository({
    AssetBundle? bundle,
    String assetPath = _defaultAssetPath,
  })  : _bundle = bundle ?? rootBundle,
        _assetPath = assetPath;

  /// Set to a raw JSON URL to enable live updates without redeploy.
  static const String? _remoteUrl = null;
  static const String _defaultAssetPath = 'assets/data/experience.json';
  final AssetBundle _bundle;
  final String _assetPath;

  Future<List<ExperienceEntry>> fetchExperiences() async {
    final String? remoteUrl = _remoteUrl;
    if (remoteUrl != null) {
      try {
        final http.Response response = await http.get(Uri.parse(remoteUrl));
        if (response.statusCode == 200) {
          final dynamic remoteDecoded = jsonDecode(response.body);
          final List<ExperienceEntry> remoteExperiences =
              _mapExperiences(remoteDecoded);
          if (remoteExperiences.isNotEmpty) {
            log(
              'ExperienceRepository: loaded ${remoteExperiences.length} '
              'entries from $remoteUrl',
              name: 'ExperienceRepository',
            );
            return remoteExperiences;
          }
          log(
            'ExperienceRepository: remote experience list is empty, falling '
            'back to $_assetPath',
            name: 'ExperienceRepository',
          );
        } else {
          log(
            'ExperienceRepository: remote request failed with status '
            '${response.statusCode}, falling back to $_assetPath',
            name: 'ExperienceRepository',
          );
        }
      } catch (e, st) {
        log(
          'ExperienceRepository: remote fetch failed, falling back to '
          '$_assetPath',
          name: 'ExperienceRepository',
          error: e,
          stackTrace: st,
        );
      }
    }

    try {
      final String s = await _bundle.loadString(_assetPath);
      final dynamic decoded = jsonDecode(s);
      final List<ExperienceEntry> result = _mapExperiences(decoded);
      log(
        'ExperienceRepository: loaded ${result.length} entries from '
        '$_assetPath',
        name: 'ExperienceRepository',
      );
      return result;
    } catch (e, st) {
      // Surface failures so the view can show its error state instead of an
      // empty timeline that hides a broken or missing asset.
      log(
        'ExperienceRepository: failed to load $_assetPath',
        name: 'ExperienceRepository',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  List<ExperienceEntry> _mapExperiences(dynamic decoded) {
    if (decoded is! List) {
      throw FormatException(
        'Expected a JSON list in $_assetPath, got ${decoded.runtimeType}',
      );
    }
    final List<ExperienceEntry> result = <ExperienceEntry>[];
    for (int i = 0; i < decoded.length; i++) {
      final dynamic item = decoded[i];
      if (item is! Map<String, dynamic>) {
        log(
          'ExperienceRepository: skipping entry at index $i '
          '(unexpected type ${item.runtimeType})',
          name: 'ExperienceRepository',
        );
        continue;
      }
      result.add(ExperienceEntry.fromJson(item));
    }
    return result;
  }
}
