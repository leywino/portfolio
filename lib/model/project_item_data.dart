import 'dart:developer';

import 'package:material_ui/material_ui.dart';

/// One project case study from `assets/data/projects.json`.
///
/// Unknown JSON keys are ignored; [toJson] only emits fields the app models.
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
    this.technologyUsed,
    this.isPublic = false,
    this.isOnPlayStore = false,
    this.isLive = false,
    this.gitHubUrl = "",
    this.playStoreUrl = "",
    this.webUrl = "",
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

    return ProjectItemData(
      title: readRequiredString('title'),
      image: readRequiredString('image'),
      coverUrl: readRequiredString('coverUrl'),
      subtitle: readRequiredString('subtitle'),
      portfolioDescription: readRequiredString('portfolioDescription'),
      platform: readRequiredString('platform'),
      category: readRequiredString('category'),
      primaryColor: _colorFromJson(json['primaryColor']) ?? Colors.black,
      designer: readNullableString('designer'),
      technologyUsed: readNullableString('technologyUsed'),
      projectAssets: projectAssets is List
          ? projectAssets.whereType<String>().toList()
          : const [],
      isPublic: readBool('isPublic'),
      gitHubUrl: readString('gitHubUrl'),
      isOnPlayStore: readBool('isOnPlayStore'),
      playStoreUrl: readString('playStoreUrl'),
      isLive: readBool('isLive'),
      webUrl: readString('webUrl'),
    );
  }

  final Color primaryColor;
  final String image;
  final String coverUrl;
  final String category;
  final List<String> projectAssets;
  final String portfolioDescription;
  final String title;
  final String subtitle;
  final String platform;
  final String? designer;
  final bool isPublic;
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
        'designer': designer,
        'projectAssets': projectAssets,
        'technologyUsed': technologyUsed,
        'isPublic': isPublic,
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
