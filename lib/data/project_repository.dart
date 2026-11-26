import 'dart:convert';
import 'dart:developer';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:personal_portfolio/ui/widgets/project_item.dart';

class ProjectRepository {
  ProjectRepository({
    AssetBundle? bundle,
    String assetPath = _defaultAssetPath,
  })  : _bundle = bundle ?? rootBundle,
        _assetPath = assetPath;

  /// Set to a raw JSON URL to enable live updates without redeploy.
  static const String? _remoteUrl = null;
  static const String _defaultAssetPath = 'assets/data/projects.json';
  final AssetBundle _bundle;
  final String _assetPath;

  Future<List<ProjectItemData>> fetchProjects() async {
    final String? remoteUrl = _remoteUrl;
    if (remoteUrl != null) {
      try {
        final http.Response response = await http.get(Uri.parse(remoteUrl));
        if (response.statusCode == 200) {
          final dynamic remoteDecoded = jsonDecode(response.body);
          final List<ProjectItemData> remoteProjects =
              _mapProjects(remoteDecoded);
          if (remoteProjects.isNotEmpty) {
            log(
              'ProjectRepository: loaded ${remoteProjects.length} projects '
              'from $remoteUrl',
              name: 'ProjectRepository',
            );
            return remoteProjects;
          }
          log(
            'ProjectRepository: remote project list is empty, falling back '
            'to $_assetPath',
            name: 'ProjectRepository',
          );
        } else {
          log(
            'ProjectRepository: remote request failed with status '
            '${response.statusCode}, falling back to $_assetPath',
            name: 'ProjectRepository',
          );
        }
      } catch (e, st) {
        log(
          'ProjectRepository: remote fetch failed, falling back to $_assetPath',
          name: 'ProjectRepository',
          error: e,
          stackTrace: st,
        );
      }
    }

    try {
      final String s = await _bundle.loadString(_assetPath);
      final dynamic decoded = jsonDecode(s);
      final List<ProjectItemData> result = _mapProjects(decoded);
      log(
        'ProjectRepository: loaded ${result.length} projects from $_assetPath',
        name: 'ProjectRepository',
      );
      return result;
    } catch (e, st) {
      log(
        'ProjectRepository: failed to load $_assetPath',
        name: 'ProjectRepository',
        error: e,
        stackTrace: st,
      );
      return [];
    }
  }

  List<ProjectItemData> _mapProjects(dynamic decoded) {
    if (decoded is! List) return [];
    final List<ProjectItemData> result = <ProjectItemData>[];
    for (int i = 0; i < decoded.length; i++) {
      final dynamic item = decoded[i];
      if (item is! Map<String, dynamic>) {
        log(
          'ProjectRepository: skipping entry at index $i '
          '(unexpected type ${item.runtimeType})',
          name: 'ProjectRepository',
        );
        continue;
      }
      result.add(ProjectItemData.fromJson(item));
    }
    return result;
  }
}
