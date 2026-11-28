import 'dart:developer';

import 'package:material_ui/material_ui.dart';

/// One project case study, parsed from `assets/data/projects.json`.
///
/// Lives in the model layer because both the data layer and the UI consume it;
/// the widget library in `ui/widgets/project_item.dart` only renders it.
class ProjectItemData {
  ProjectItemData({
    required this.title,
    required this.image,
    required this.coverUrl,
    required this.subtitle,
    required this.portfolioDescription,
    required this.platform,
    required this.primaryColor,
    required this.category,
    this.designer,
    this.projectAssets = const [],
    this.imageSize,
    this.technologyUsed,
    this.isPublic = false,
    this.isOnPlayStore = false,
    this.isLive = false,
    this.gitHubUrl = "",
    this.hasBeenReleased = true,
    this.playStoreUrl = "",
    this.webUrl = "",
    this.navTitleColor = Colors.grey,
    this.navSelectedTitleColor = Colors.black,
    this.appLogoColor = Colors.black,
  });

  factory ProjectItemData.fromJson(Map<String, dynamic> json) {
    String readRequiredString(String key) {
      final dynamic value = json[key];
      if (value is String) return value;
      log(
        'ProjectItemData.fromJson: missing required string "$key", '
        'defaulting to an empty string',
        name: 'ProjectItemData',
      );
      return "";
    }

    String readString(String key, {String fallback = ""}) {
      final dynamic value = json[key];
      return value is String ? value : fallback;
    }

    String? readNullableString(String key) {
      final dynamic value = json[key];
      return value is String ? value : null;
    }

    bool readBool(String key, {bool fallback = false}) {
      final dynamic value = json[key];
      return value is bool ? value : fallback;
    }

    final dynamic projectAssets = json['projectAssets'];
    final dynamic imageSize = json['imageSize'];

    return ProjectItemData(
      title: readRequiredString('title'),
      image: readRequiredString('image'),
      coverUrl: readRequiredString('coverUrl'),
      subtitle: readRequiredString('subtitle'),
      portfolioDescription: readRequiredString('portfolioDescription'),
      platform: readRequiredString('platform'),
      category: readRequiredString('category'),
      primaryColor: _colorFromJson(json['primaryColor']) ?? Colors.black,
      navTitleColor: _colorFromJson(json['navTitleColor']) ?? Colors.grey,
      navSelectedTitleColor:
          _colorFromJson(json['navSelectedTitleColor']) ?? Colors.black,
      appLogoColor: _colorFromJson(json['appLogoColor']) ?? Colors.black,
      designer: readNullableString('designer'),
      technologyUsed: readNullableString('technologyUsed'),
      projectAssets: projectAssets is List
          ? projectAssets.whereType<String>().toList()
          : const [],
      imageSize: imageSize is num ? imageSize.toDouble() : null,
      isPublic: readBool('isPublic'),
      hasBeenReleased: readBool('hasBeenReleased', fallback: true),
      gitHubUrl: readString('gitHubUrl'),
      isOnPlayStore: readBool('isOnPlayStore'),
      playStoreUrl: readString('playStoreUrl'),
      isLive: readBool('isLive'),
      webUrl: readString('webUrl'),
    );
  }

  final Color primaryColor;
  final Color navTitleColor;
  final Color navSelectedTitleColor;
  final Color appLogoColor;
  final String image;
  final String coverUrl;
  final String category;
  final List<String> projectAssets;
  final String portfolioDescription;
  final double? imageSize;
  final String title;
  final String subtitle;
  final String platform;
  final String? designer;
  final bool isPublic;
  final bool hasBeenReleased;
  final String gitHubUrl;
  final bool isOnPlayStore;
  final String playStoreUrl;
  final bool isLive;
  final String webUrl;
  final String? technologyUsed;

  /// Parsed once per instance instead of on every card rebuild.
  late final List<String> technologyTags = _parseTechnologyTags(technologyUsed);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'title': title,
        'image': image,
        'coverUrl': coverUrl,
        'subtitle': subtitle,
        'portfolioDescription': portfolioDescription,
        'platform': platform,
        'category': category,
        'primaryColor': _colorToHex(primaryColor),
        'navTitleColor': _colorToHex(navTitleColor),
        'navSelectedTitleColor': _colorToHex(navSelectedTitleColor),
        'appLogoColor': _colorToHex(appLogoColor),
        'designer': designer,
        'projectAssets': projectAssets,
        'imageSize': imageSize,
        'technologyUsed': technologyUsed,
        'isPublic': isPublic,
        'hasBeenReleased': hasBeenReleased,
        'gitHubUrl': gitHubUrl,
        'isOnPlayStore': isOnPlayStore,
        'playStoreUrl': playStoreUrl,
        'isLive': isLive,
        'webUrl': webUrl,
      };
}

List<String> _parseTechnologyTags(String? value) {
  if (value == null) return const <String>[];
  final Iterable<String> tags = value
      .split(',')
      .map((String tag) => tag.trim())
      .where((String tag) => tag.isNotEmpty);
  return List<String>.unmodifiable(tags);
}

String _colorToHex(Color color) =>
    '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';

Color? _colorFromJson(dynamic value) {
  if (value is! String) return null;
  final String hex = value
      .trim()
      .replaceFirst('#', '')
      .replaceFirst('0x', '')
      .replaceFirst('0X', '');
  if (hex.length == 6) {
    final int? parsed = int.tryParse('FF$hex', radix: 16);
    return parsed == null ? null : Color(parsed);
  }
  if (hex.length == 8) {
    final int? parsed = int.tryParse(hex, radix: 16);
    return parsed == null ? null : Color(parsed);
  }
  log(
    'ProjectItemData.fromJson: invalid color "$value"',
    name: 'ProjectItemData',
  );
  return null;
}
