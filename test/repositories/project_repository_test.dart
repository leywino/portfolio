import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:personal_portfolio/data/asset_json_repository.dart';
import 'package:personal_portfolio/data/project_repository.dart';
import 'package:personal_portfolio/model/project_item_data.dart';

import '../helpers/project_fixtures.dart';

// Extends the base bundle rather than [CachingAssetBundle]: the latter caches
// loadString results itself, which would hide the repository cache.
class _FakeAssetBundle extends AssetBundle {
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

  setUp(ProjectRepository.clearCache);
  tearDown(ProjectRepository.clearCache);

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

    test('throws a malformed-JSON failure instead of a silent empty list', () {
      final ProjectRepository repository = ProjectRepository(
        bundle: _FakeAssetBundle(<String, String>{
          'fake/projects.json': '{not valid json',
        }),
        assetPath: 'fake/projects.json',
      );

      expect(
        repository.fetchProjects(),
        throwsA(
          isA<ContentLoadException>().having(
            (ContentLoadException e) => e.failure,
            'failure',
            ContentFailure.malformedJson,
          ),
        ),
      );
    });

    test('throws an invalid-shape failure when the JSON root is not a list',
        () {
      final ProjectRepository repository = ProjectRepository(
        bundle: _FakeAssetBundle(<String, String>{
          'fake/projects.json': '{"projects": []}',
        }),
        assetPath: 'fake/projects.json',
      );

      expect(
        repository.fetchProjects(),
        throwsA(
          isA<ContentLoadException>().having(
            (ContentLoadException e) => e.failure,
            'failure',
            ContentFailure.invalidShape,
          ),
        ),
      );
    });

    test('throws an asset failure when the asset is missing', () {
      final ProjectRepository repository = ProjectRepository(
        bundle: _FakeAssetBundle(const <String, String>{}),
        assetPath: 'fake/missing.json',
      );

      expect(
        repository.fetchProjects(),
        throwsA(
          isA<ContentLoadException>()
              .having(
                (ContentLoadException e) => e.failure,
                'failure',
                ContentFailure.assetUnavailable,
              )
              .having(
                (ContentLoadException e) => e.source,
                'source',
                'fake/missing.json',
              ),
        ),
      );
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

    test('caches parsed entries for the same bundle and asset path', () async {
      final _FakeAssetBundle bundle = _FakeAssetBundle(<String, String>{
        'fake/projects.json': jsonEncode(<dynamic>[validProjectJson()]),
      });
      final ProjectRepository repository = ProjectRepository(
        bundle: bundle,
        assetPath: 'fake/projects.json',
      );

      final List<ProjectItemData> first = await repository.fetchProjects();
      final List<ProjectItemData> second = await repository.fetchProjects();

      expect(bundle.loadCount, 1);
      expect(identical(first, second), isTrue);
    });

    test('invalidateCache forces the next load to re-read the source',
        () async {
      final _FakeAssetBundle bundle = _FakeAssetBundle(<String, String>{
        'fake/projects.json': jsonEncode(<dynamic>[validProjectJson()]),
      });
      final ProjectRepository repository = ProjectRepository(
        bundle: bundle,
        assetPath: 'fake/projects.json',
      );

      await repository.fetchProjects();
      repository.invalidateCache();
      await repository.fetchProjects();

      expect(bundle.loadCount, 2);
    });

    test('does not cache failures', () async {
      final _FakeAssetBundle bundle = _FakeAssetBundle(<String, String>{
        'fake/projects.json': '{broken',
      });
      final ProjectRepository repository = ProjectRepository(
        bundle: bundle,
        assetPath: 'fake/projects.json',
      );

      await expectLater(
        repository.fetchProjects(),
        throwsA(isA<ContentLoadException>()),
      );
      await expectLater(
        repository.fetchProjects(),
        throwsA(isA<ContentLoadException>()),
      );

      expect(bundle.loadCount, 2);
    });

    test('shares one parse between separate repository instances', () async {
      final _FakeAssetBundle bundle = _FakeAssetBundle(<String, String>{
        'fake/projects.json': jsonEncode(<dynamic>[validProjectJson()]),
      });

      final List<ProjectItemData> home = await ProjectRepository(
        bundle: bundle,
        assetPath: 'fake/projects.json',
      ).fetchProjects();
      final List<ProjectItemData> grid = await ProjectRepository(
        bundle: bundle,
        assetPath: 'fake/projects.json',
      ).fetchProjects();

      expect(bundle.loadCount, 1);
      expect(identical(home, grid), isTrue);
    });

    group('remote source', () {
      test('uses the remote payload when it loads', () async {
        final _FakeAssetBundle bundle = _FakeAssetBundle(<String, String>{
          'fake/projects.json': jsonEncode(<dynamic>[validProjectJson()]),
        });
        final http.Client client = MockClient(
          (http.Request request) async => http.Response(
            jsonEncode(<dynamic>[
              <String, dynamic>{'title': 'Remote Project'},
            ]),
            200,
          ),
        );

        final List<ProjectItemData> projects = await ProjectRepository(
          bundle: bundle,
          assetPath: 'fake/projects.json',
          remoteUrl: 'https://example.com/projects.json',
          httpClient: client,
        ).fetchProjects();

        expect(projects.single.title, 'Remote Project');
        expect(bundle.loadCount, 0);
      });

      test('falls back to the asset when the remote status is not 200',
          () async {
        final _FakeAssetBundle bundle = _FakeAssetBundle(<String, String>{
          'fake/projects.json': jsonEncode(<dynamic>[
            <String, dynamic>{'title': 'Bundled Project'},
          ]),
        });
        final http.Client client = MockClient(
          (http.Request request) async => http.Response('nope', 503),
        );

        final List<ProjectItemData> projects = await ProjectRepository(
          bundle: bundle,
          assetPath: 'fake/projects.json',
          remoteUrl: 'https://example.com/projects.json',
          httpClient: client,
        ).fetchProjects();

        expect(projects.single.title, 'Bundled Project');
        expect(bundle.loadCount, 1);
      });

      test('falls back to the asset when the remote payload is invalid',
          () async {
        final _FakeAssetBundle bundle = _FakeAssetBundle(<String, String>{
          'fake/projects.json': jsonEncode(<dynamic>[
            <String, dynamic>{'title': 'Bundled Project'},
          ]),
        });
        final http.Client client = MockClient(
          (http.Request request) async => http.Response('{broken', 200),
        );

        final List<ProjectItemData> projects = await ProjectRepository(
          bundle: bundle,
          assetPath: 'fake/projects.json',
          remoteUrl: 'https://example.com/projects.json',
          httpClient: client,
        ).fetchProjects();

        expect(projects.single.title, 'Bundled Project');
      });

      test('falls back to the asset when the request throws', () async {
        final _FakeAssetBundle bundle = _FakeAssetBundle(<String, String>{
          'fake/projects.json': jsonEncode(<dynamic>[
            <String, dynamic>{'title': 'Bundled Project'},
          ]),
        });
        final http.Client client = MockClient(
          (http.Request request) async => throw StateError('offline'),
        );

        final List<ProjectItemData> projects = await ProjectRepository(
          bundle: bundle,
          assetPath: 'fake/projects.json',
          remoteUrl: 'https://example.com/projects.json',
          httpClient: client,
        ).fetchProjects();

        expect(projects.single.title, 'Bundled Project');
      });
    });
  });
}
