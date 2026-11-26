import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constant_colors.dart';
import 'package:personal_portfolio/ui/widgets/project_item.dart';

import '../helpers/project_fixtures.dart';

void main() {
  group('ProjectItemData.fromJson', () {
    test('parses a complete payload', () {
      final ProjectItemData project =
          ProjectItemData.fromJson(validProjectJson());

      expect(project.title, 'Leywino Portfolio');
      expect(project.image,
          'assets/images/led_zeppelin/led_zeppelin_1.webp');
      expect(project.coverUrl, 'https://example.com/covers/portfolio.png');
      expect(project.subtitle, 'Personal portfolio website');
      expect(project.portfolioDescription,
          'A responsive Flutter web portfolio.');
      expect(project.platform, 'Flutter Web');
      expect(project.category, 'Web');
      expect(project.primaryColor, const Color(0xFF56595B));
      expect(project.navTitleColor, const Color(0xFF9E9E9E));
      expect(project.navSelectedTitleColor, const Color(0xFF000000));
      expect(project.appLogoColor, const Color(0xFF000000));
      expect(project.designer, isNull);
      expect(project.technologyUsed, 'Flutter, Dart');
      expect(project.projectAssets, <String>[
        'assets/images/led_zeppelin/led_zeppelin_1.webp',
      ]);
      expect(project.imageSize, 200.0);
      expect(project.isPublic, isTrue);
      expect(project.hasBeenReleased, isTrue);
      expect(project.gitHubUrl, 'https://github.com/leywino');
      expect(project.isOnPlayStore, isFalse);
      expect(project.playStoreUrl, '');
      expect(project.isLive, isTrue);
      expect(project.webUrl, 'https://example.com');
    });

    test('applies defaults when the payload is empty', () {
      final ProjectItemData project =
          ProjectItemData.fromJson(<String, dynamic>{});

      expect(project.title, '');
      expect(project.image, '');
      expect(project.coverUrl, '');
      expect(project.subtitle, '');
      expect(project.portfolioDescription, '');
      expect(project.platform, '');
      expect(project.category, '');
      expect(project.primaryColor, kBlack);
      expect(project.navTitleColor, kGrey);
      expect(project.navSelectedTitleColor, kBlack);
      expect(project.appLogoColor, kBlack);
      expect(project.designer, isNull);
      expect(project.technologyUsed, isNull);
      expect(project.projectAssets, isEmpty);
      expect(project.imageSize, isNull);
      expect(project.isPublic, isFalse);
      expect(project.hasBeenReleased, isTrue);
      expect(project.gitHubUrl, '');
      expect(project.isOnPlayStore, isFalse);
      expect(project.playStoreUrl, '');
      expect(project.isLive, isFalse);
      expect(project.webUrl, '');
    });

    test('accepts null optional fields', () {
      final Map<String, dynamic> json = validProjectJson()
        ..['designer'] = null
        ..['technologyUsed'] = null
        ..['imageSize'] = null
        ..['projectAssets'] = null;

      final ProjectItemData project = ProjectItemData.fromJson(json);

      expect(project.designer, isNull);
      expect(project.technologyUsed, isNull);
      expect(project.imageSize, isNull);
      expect(project.projectAssets, isEmpty);
    });

    test('falls back safely on invalid field types', () {
      final Map<String, dynamic> json = <String, dynamic>{
        'title': 42,
        'image': false,
        'coverUrl': <String>[],
        'subtitle': null,
        'portfolioDescription': 1.5,
        'platform': const <String, dynamic>{},
        'category': true,
        'primaryColor': 0xFF56595B,
        'navTitleColor': '',
        'navSelectedTitleColor': 'not-a-color',
        'appLogoColor': null,
        'designer': 12,
        'technologyUsed': const <String, dynamic>{},
        'projectAssets': 'not-a-list',
        'imageSize': '200',
        'isPublic': 'true',
        'hasBeenReleased': 0,
        'gitHubUrl': 7,
        'isOnPlayStore': 'yes',
        'playStoreUrl': null,
        'isLive': 1,
        'webUrl': <String>[],
      };

      final ProjectItemData project = ProjectItemData.fromJson(json);

      expect(project.title, '');
      expect(project.image, '');
      expect(project.coverUrl, '');
      expect(project.subtitle, '');
      expect(project.portfolioDescription, '');
      expect(project.platform, '');
      expect(project.category, '');
      expect(project.primaryColor, kBlack);
      expect(project.navTitleColor, kGrey);
      expect(project.navSelectedTitleColor, kBlack);
      expect(project.appLogoColor, kBlack);
      expect(project.designer, isNull);
      expect(project.technologyUsed, isNull);
      expect(project.projectAssets, isEmpty);
      expect(project.imageSize, isNull);
      expect(project.isPublic, isFalse);
      expect(project.hasBeenReleased, isTrue);
      expect(project.gitHubUrl, '');
      expect(project.isOnPlayStore, isFalse);
      expect(project.playStoreUrl, '');
      expect(project.isLive, isFalse);
      expect(project.webUrl, '');
    });

    test('keeps only string entries in projectAssets', () {
      final Map<String, dynamic> json = validProjectJson()
        ..['projectAssets'] = <dynamic>[
          'a.png',
          1,
          null,
          'b.png',
          <String>['nested'],
        ];

      final ProjectItemData project = ProjectItemData.fromJson(json);

      expect(project.projectAssets, <String>['a.png', 'b.png']);
    });

    test('converts integer imageSize to double', () {
      final Map<String, dynamic> json = validProjectJson()
        ..['imageSize'] = 150;

      final ProjectItemData project = ProjectItemData.fromJson(json);

      expect(project.imageSize, 150.0);
      expect(project.imageSize, isA<double>());
    });
  });

  group('color parsing via primaryColor', () {
    Color parsePrimaryColor(dynamic value) {
      return ProjectItemData.fromJson(<String, dynamic>{
        'primaryColor': value,
      }).primaryColor;
    }

    test('parses #RRGGBB', () {
      expect(parsePrimaryColor('#EFEFE9'), const Color(0xFFEFEFE9));
    });

    test('parses RRGGBB without a prefix', () {
      expect(parsePrimaryColor('EFEFE9'), const Color(0xFFEFEFE9));
      expect(parsePrimaryColor('efefe9'), const Color(0xFFEFEFE9));
    });

    test('parses #AARRGGBB', () {
      expect(parsePrimaryColor('#88F4806D'), const Color(0x88F4806D));
      expect(parsePrimaryColor('88F4806D'), const Color(0x88F4806D));
    });

    test('parses 0x and 0X prefixes', () {
      expect(parsePrimaryColor('0xFF56595B'), const Color(0xFF56595B));
      expect(parsePrimaryColor('0x56595B'), const Color(0xFF56595B));
      expect(parsePrimaryColor('0X56595B'), const Color(0xFF56595B));
    });

    test('trims surrounding whitespace', () {
      expect(parsePrimaryColor('  #EFEFE9  '), const Color(0xFFEFEFE9));
    });

    test('falls back to black for invalid or non-string values', () {
      expect(parsePrimaryColor('zzz'), kBlack);
      expect(parsePrimaryColor('#12345'), kBlack);
      expect(parsePrimaryColor('#1234567'), kBlack);
      expect(parsePrimaryColor(''), kBlack);
      expect(parsePrimaryColor(null), kBlack);
      expect(parsePrimaryColor(42), kBlack);
      expect(parsePrimaryColor(<String>['#EFEFE9']), kBlack);
    });

    test('applies the per-field color fallbacks', () {
      final ProjectItemData project = ProjectItemData.fromJson(
        <String, dynamic>{
          'navTitleColor': 'invalid',
          'navSelectedTitleColor': 'invalid',
          'appLogoColor': 'invalid',
        },
      );

      expect(project.navTitleColor, kGrey);
      expect(project.navSelectedTitleColor, kBlack);
      expect(project.appLogoColor, kBlack);
    });
  });

  group('ProjectItemData.toJson', () {
    test('round-trips a complete payload', () {
      final ProjectItemData original =
          ProjectItemData.fromJson(validProjectJson());
      final Map<String, dynamic> json = original.toJson();
      final ProjectItemData copy = ProjectItemData.fromJson(json);

      expect(json['primaryColor'], '#FF56595B');
      expect(json['navTitleColor'], '#FF9E9E9E');
      expect(json['navSelectedTitleColor'], '#FF000000');
      expect(json['appLogoColor'], '#FF000000');
      expect(json['designer'], isNull);
      expect(json['imageSize'], 200.0);
      expect(json['projectAssets'], original.projectAssets);

      expect(copy.title, original.title);
      expect(copy.image, original.image);
      expect(copy.coverUrl, original.coverUrl);
      expect(copy.subtitle, original.subtitle);
      expect(copy.portfolioDescription, original.portfolioDescription);
      expect(copy.platform, original.platform);
      expect(copy.category, original.category);
      expect(copy.primaryColor, original.primaryColor);
      expect(copy.navTitleColor, original.navTitleColor);
      expect(copy.navSelectedTitleColor, original.navSelectedTitleColor);
      expect(copy.appLogoColor, original.appLogoColor);
      expect(copy.designer, original.designer);
      expect(copy.projectAssets, original.projectAssets);
      expect(copy.imageSize, original.imageSize);
      expect(copy.technologyUsed, original.technologyUsed);
      expect(copy.isPublic, original.isPublic);
      expect(copy.hasBeenReleased, original.hasBeenReleased);
      expect(copy.gitHubUrl, original.gitHubUrl);
      expect(copy.isOnPlayStore, original.isOnPlayStore);
      expect(copy.playStoreUrl, original.playStoreUrl);
      expect(copy.isLive, original.isLive);
      expect(copy.webUrl, original.webUrl);
    });

    test('serializes alpha colors as #AARRGGBB', () {
      final ProjectItemData project = ProjectItemData.fromJson(
        <String, dynamic>{'primaryColor': '#88F4806D'},
      );

      expect(project.toJson()['primaryColor'], '#88F4806D');
    });
  });
}
