import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_portfolio/data/project_repository.dart';
import 'package:personal_portfolio/ui/widgets/project_item.dart';

import '../helpers/project_fixtures.dart';

class _FakeAssetBundle extends CachingAssetBundle {
  _FakeAssetBundle(this.contents);

  final Map<String, String> contents;
  int loadCount = 0;

  @override
  Future<ByteData> load(String key) async {
    loadCount++;
    final String? value = contents[key];
    if (value == null) {
      throw StateError('Asset not found: $key');
    }
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(value)));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProjectRepository.fetchProjects', () {
    test('loads the bundled projects.json asset', () async {
      final List<ProjectItemData> projects =
          await ProjectRepository().fetchProjects();

      expect(projects, hasLength(3));
      expect(
        projects.map((ProjectItemData p) => p.title),
        containsAll(<String>[
          'AnimeTint',
          'WakePoint',
          'Almanac',
        ]),
      );
      expect(projects.first.image, isNotEmpty);
      expect(projects.first.projectAssets, isNotEmpty);
    });

    test('every bundled project artwork exists in the asset bundle', () async {
      final List<ProjectItemData> projects =
          await ProjectRepository().fetchProjects();

      for (final ProjectItemData project in projects) {
        expect(project.image, isNotEmpty, reason: project.title);
        // Throws if the file is missing or its directory is not declared in
        // pubspec.yaml, which is how the previous broken artwork slipped in.
        await rootBundle.load(project.image);
        for (final String asset in project.projectAssets) {
          await rootBundle.load(asset);
        }
      }
    });

    test('parses projects from an injected asset bundle', () async {
      final _FakeAssetBundle bundle = _FakeAssetBundle(<String, String>{
        'fake/projects.json': jsonEncode(<dynamic>[validProjectJson()]),
      });

      final List<ProjectItemData> projects = await ProjectRepository(
        bundle: bundle,
        assetPath: 'fake/projects.json',
      ).fetchProjects();

      expect(bundle.loadCount, 1);
      expect(projects, hasLength(1));
      expect(projects.single.title, 'Leywino Portfolio');
    });

    test('returns an empty list for an empty JSON array', () async {
      final List<ProjectItemData> projects = await ProjectRepository(
        bundle: _FakeAssetBundle(<String, String>{
          'fake/projects.json': '[]',
        }),
        assetPath: 'fake/projects.json',
      ).fetchProjects();

      expect(projects, isEmpty);
    });

    test('returns an empty list for malformed JSON', () async {
      final List<ProjectItemData> projects = await ProjectRepository(
        bundle: _FakeAssetBundle(<String, String>{
          'fake/projects.json': '{not valid json',
        }),
        assetPath: 'fake/projects.json',
      ).fetchProjects();

      expect(projects, isEmpty);
    });

    test('returns an empty list when the JSON root is not a list', () async {
      final List<ProjectItemData> projects = await ProjectRepository(
        bundle: _FakeAssetBundle(<String, String>{
          'fake/projects.json': '{"projects": []}',
        }),
        assetPath: 'fake/projects.json',
      ).fetchProjects();

      expect(projects, isEmpty);
    });

    test('returns an empty list when the asset is missing', () async {
      final List<ProjectItemData> projects = await ProjectRepository(
        bundle: _FakeAssetBundle(const <String, String>{}),
        assetPath: 'fake/missing.json',
      ).fetchProjects();

      expect(projects, isEmpty);
    });

    test('skips non-map entries in the project list', () async {
      final _FakeAssetBundle bundle = _FakeAssetBundle(<String, String>{
        'fake/projects.json': jsonEncode(<dynamic>[
          1,
          'not-a-project',
          null,
          validProjectJson(),
          <String, dynamic>{'title': 'Second Project'},
        ]),
      });

      final List<ProjectItemData> projects = await ProjectRepository(
        bundle: bundle,
        assetPath: 'fake/projects.json',
      ).fetchProjects();

      expect(projects, hasLength(2));
      expect(projects[0].title, 'Leywino Portfolio');
      expect(projects[1].title, 'Second Project');
    });
  });
}
