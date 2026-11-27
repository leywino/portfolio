import 'package:flutter_test/flutter_test.dart';
import 'package:personal_portfolio/model/experience_model.dart';

import '../helpers/experience_fixtures.dart';

void main() {
  group('ExperienceEntry.fromJson', () {
    test('parses a complete payload', () {
      final ExperienceEntry entry =
          ExperienceEntry.fromJson(validExperienceJson());

      expect(entry.role, 'Flutter Developer');
      expect(entry.organization, 'Resolute India · Aluva, Kerala');
      expect(entry.period, 'Nov 2023 – Mar 2025');
      expect(
        entry.summary,
        'Android-focused Flutter developer on production apps.',
      );
      expect(entry.highlights, <String>[
        'Built custom Flutter plugins in Kotlin.',
        'Reduced app start-up time by 20%.',
      ]);
      expect(entry.tags, <String>['Flutter', 'Kotlin', 'Bloc']);
    });

    test('applies defaults when the payload is empty', () {
      final ExperienceEntry entry =
          ExperienceEntry.fromJson(<String, dynamic>{});

      expect(entry.role, '');
      expect(entry.organization, '');
      expect(entry.period, '');
      expect(entry.summary, '');
      expect(entry.highlights, isEmpty);
      expect(entry.tags, isEmpty);
    });

    test('falls back safely on invalid field types', () {
      final ExperienceEntry entry = ExperienceEntry.fromJson(
        <String, dynamic>{
          'role': 42,
          'organization': null,
          'period': <String>[],
          'summary': true,
          'highlights': 'not-a-list',
          'tags': <String, dynamic>{},
        },
      );

      expect(entry.role, '');
      expect(entry.organization, '');
      expect(entry.period, '');
      expect(entry.summary, '');
      expect(entry.highlights, isEmpty);
      expect(entry.tags, isEmpty);
    });

    test('keeps only string entries in highlights and tags', () {
      final Map<String, dynamic> json = validExperienceJson()
        ..['highlights'] = <dynamic>[
          'kept',
          1,
          null,
          'also kept',
          <String>['nested'],
        ]
        ..['tags'] = <dynamic>[
          'Flutter',
          false,
          'Dart',
        ];

      final ExperienceEntry entry = ExperienceEntry.fromJson(json);

      expect(entry.highlights, <String>['kept', 'also kept']);
      expect(entry.tags, <String>['Flutter', 'Dart']);
    });

    test('accepts null optional lists', () {
      final Map<String, dynamic> json = validExperienceJson()
        ..['highlights'] = null
        ..['tags'] = null;

      final ExperienceEntry entry = ExperienceEntry.fromJson(json);

      expect(entry.highlights, isEmpty);
      expect(entry.tags, isEmpty);
    });
  });

  group('ExperienceEntry.toJson', () {
    test('round-trips a complete payload', () {
      final ExperienceEntry original =
          ExperienceEntry.fromJson(validExperienceJson());
      final Map<String, dynamic> json = original.toJson();
      final ExperienceEntry copy = ExperienceEntry.fromJson(json);

      expect(json['role'], original.role);
      expect(json['organization'], original.organization);
      expect(json['period'], original.period);
      expect(json['summary'], original.summary);
      expect(json['highlights'], original.highlights);
      expect(json['tags'], original.tags);

      expect(copy.role, original.role);
      expect(copy.organization, original.organization);
      expect(copy.period, original.period);
      expect(copy.summary, original.summary);
      expect(copy.highlights, original.highlights);
      expect(copy.tags, original.tags);
    });
  });
}
