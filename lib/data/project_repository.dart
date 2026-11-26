import 'dart:convert';
import 'dart:developer';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:personal_portfolio/ui/widgets/project_item.dart';

class ProjectRepository {
  /// Set to a raw JSON URL to enable live updates without redeploy.
  static const String? _remoteUrl = null;
  static const String _assetPath = 'assets/data/projects.json';

  Future<List<ProjectItemData>> fetchProjects() async {
    print('fetchProjects: _remoteUrl=$_remoteUrl');
    final String? remoteUrl = _remoteUrl;
    if (remoteUrl != null) {
      try {
        final http.Response response = await http.get(Uri.parse(remoteUrl));
        if (response.statusCode == 200) {
          final dynamic remoteDecoded = jsonDecode(response.body);
          print('decoded type=${remoteDecoded.runtimeType}, '
              'count=${remoteDecoded is List ? remoteDecoded.length : "n/a"}');
          final List<ProjectItemData> remoteProjects =
              _mapProjects(remoteDecoded);
          if (remoteProjects.isNotEmpty) {
            print('ProjectRepository: loaded ${remoteProjects.length} projects '
                'from $remoteUrl');
            print('fetchProjects returning ${remoteProjects.length}');
            return remoteProjects;
          }
          print('ProjectRepository: remote project list is empty, '
              'falling back to $_assetPath');
        } else {
          print('ProjectRepository: remote request failed with status '
              '${response.statusCode}, falling back to $_assetPath');
        }
      } catch (e, st) {
        print('ProjectRepository: remote fetch failed, falling back to '
            '$_assetPath: $e\n$st');
      }
    }

    try {
      final String s = await rootBundle.loadString(_assetPath);
      print('asset length=${s.length}');
      final dynamic decoded = jsonDecode(s);
      print('decoded type=${decoded.runtimeType}, '
          'count=${decoded is List ? decoded.length : "n/a"}');
      final List<ProjectItemData> result = _mapProjects(decoded);
      print('ProjectRepository: loaded ${result.length} projects from '
          '$_assetPath');
      print('fetchProjects returning ${result.length}');
      return result;
    } catch (e, st) {
      print('ProjectRepository: failed to load $_assetPath: $e\n$st');
      print('fetchProjects returning 0 (asset load failed)');
      return [];
    }
  }

  List<ProjectItemData> _mapProjects(dynamic decoded) {
    if (decoded is! List) return [];
    final List<ProjectItemData> result = <ProjectItemData>[];
    for (int i = 0; i < decoded.length; i++) {
      final dynamic item = decoded[i];
      if (item is! Map<String, dynamic>) {
        print('fromJson skipped at index $i: type=${item.runtimeType}');
        continue;
      }
      try {
        result.add(ProjectItemData.fromJson(item));
      } catch (e) {
        print('fromJson failed at index $i: $e');
        rethrow;
      }
    }
    return result;
  }
}
