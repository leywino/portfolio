import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_portfolio/data/asset_json_repository.dart';
import 'package:personal_portfolio/data/experience_repository.dart';
import 'package:personal_portfolio/model/experience_model.dart';

import '../helpers/experience_fixtures.dart';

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

  setUp(ExperienceRepository.clearCache);
  tearDown(ExperienceRepository.clearCache);

  group('ExperienceRepository.fetchExperiences', () {
    test('loads the bundled experience.json asset', () async {
      final List<ExperienceEntry> entries =
          await ExperienceRepository().fetchExperiences();

      expect(entries, hasLength(3));
      expect(
        entries.map((ExperienceEntry e) => e.role),
        <String>[
          'Flutter Developer',
          'Flutter / Android Development',
          'Open-Source & Flutter Plugins',
        ],
      );
      expect(entries.first.period, 'Nov 2023 – Mar 2025');
      expect(entries.first.highlights, isNotEmpty);
      expect(entries.first.tags, isNotEmpty);
    });

    test('bundled entries have the fields the timeline renders', () async {
      final List<ExperienceEntry> entries =
          await ExperienceRepository().fetchExperiences();

      expect(entries, isNotEmpty);
      for (final ExperienceEntry entry in entries) {
        expect(entry.role.trim(), isNotEmpty, reason: entry.role);
        expect(entry.organization.trim(), isNotEmpty, reason: entry.role);
        expect(entry.period.trim(), isNotEmpty, reason: entry.role);
        expect(entry.summary.trim(), isNotEmpty, reason: entry.role);
        expect(entry.highlights, isNotEmpty, reason: entry.role);
        expect(entry.tags, isNotEmpty, reason: entry.role);
      }
    });

    test('parses entries from an injected asset bundle', () async {
      final _FakeAssetBundle bundle = _FakeAssetBundle(<String, String>{
        'fake/experience.json': jsonEncode(<dynamic>[validExperienceJson()]),
      });

      final List<ExperienceEntry> entries = await ExperienceRepository(
        bundle: bundle,
        assetPath: 'fake/experience.json',
      ).fetchExperiences();

      expect(bundle.loadCount, 1);
      expect(entries, hasLength(1));
      expect(entries.single.role, 'Flutter Developer');
    });

    test('returns an empty list for an empty JSON array', () async {
      final List<ExperienceEntry> entries = await ExperienceRepository(
        bundle: _FakeAssetBundle(<String, String>{
          'fake/experience.json': '[]',
        }),
        assetPath: 'fake/experience.json',
      ).fetchExperiences();

      expect(entries, isEmpty);
    });

    test('throws a malformed-JSON failure so the view can show an error', () {
      final ExperienceRepository repository = ExperienceRepository(
        bundle: _FakeAssetBundle(<String, String>{
          'fake/experience.json': '{not valid json',
        }),
        assetPath: 'fake/experience.json',
      );

      expect(
        repository.fetchExperiences(),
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
      final ExperienceRepository repository = ExperienceRepository(
        bundle: _FakeAssetBundle(<String, String>{
          'fake/experience.json': '{"experience": []}',
        }),
        assetPath: 'fake/experience.json',
      );

      expect(
        repository.fetchExperiences(),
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
      final ExperienceRepository repository = ExperienceRepository(
        bundle: _FakeAssetBundle(const <String, String>{}),
        assetPath: 'fake/missing.json',
      );

      expect(
        repository.fetchExperiences(),
        throwsA(
          isA<ContentLoadException>().having(
            (ContentLoadException e) => e.failure,
            'failure',
            ContentFailure.assetUnavailable,
          ),
        ),
      );
    });

    test('skips non-map entries in the experience list', () async {
      final _FakeAssetBundle bundle = _FakeAssetBundle(<String, String>{
        'fake/experience.json': jsonEncode(<dynamic>[
          1,
          'not-an-entry',
          null,
          validExperienceJson(),
          <String, dynamic>{'role': 'Second Role'},
        ]),
      });

      final List<ExperienceEntry> entries = await ExperienceRepository(
        bundle: bundle,
        assetPath: 'fake/experience.json',
      ).fetchExperiences();

      expect(entries, hasLength(2));
      expect(entries[0].role, 'Flutter Developer');
      expect(entries[1].role, 'Second Role');
    });

    test('caches parsed entries for the same bundle and asset path', () async {
      ExperienceRepository.clearCache();
      final _FakeAssetBundle bundle = _FakeAssetBundle(<String, String>{
        'fake/experience.json': jsonEncode(<dynamic>[validExperienceJson()]),
      });
      final ExperienceRepository repository = ExperienceRepository(
        bundle: bundle,
        assetPath: 'fake/experience.json',
      );

      final List<ExperienceEntry> first = await repository.fetchExperiences();
      final List<ExperienceEntry> second = await repository.fetchExperiences();

      expect(bundle.loadCount, 1);
      expect(identical(first, second), isTrue);

      ExperienceRepository.clearCache();
      await repository.fetchExperiences();
      expect(bundle.loadCount, 2);
    });

    test('does not cache failures', () async {
      ExperienceRepository.clearCache();
      final _FakeAssetBundle bundle = _FakeAssetBundle(<String, String>{
        'fake/experience.json': '{broken',
      });
      final ExperienceRepository repository = ExperienceRepository(
        bundle: bundle,
        assetPath: 'fake/experience.json',
      );

      await expectLater(
        repository.fetchExperiences(),
        throwsA(isA<ContentLoadException>()),
      );
      await expectLater(
        repository.fetchExperiences(),
        throwsA(isA<ContentLoadException>()),
      );

      expect(bundle.loadCount, 2);
    });
  });
}
