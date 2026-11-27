import 'dart:developer';

/// A single entry in the experience timeline.
class ExperienceEntry {
  const ExperienceEntry({
    required this.role,
    required this.organization,
    required this.period,
    required this.summary,
    this.highlights = const <String>[],
    this.tags = const <String>[],
  });

  factory ExperienceEntry.fromJson(Map<String, dynamic> json) {
    String readRequiredString(String key) {
      final dynamic value = json[key];
      if (value is String) return value;
      log(
        'ExperienceEntry.fromJson: missing required string "$key", '
        'defaulting to an empty string',
        name: 'ExperienceEntry',
      );
      return "";
    }

    List<String> readStringList(String key) {
      final dynamic value = json[key];
      if (value is! List) return const <String>[];
      final List<String> result = <String>[];
      for (final dynamic item in value) {
        if (item is String) {
          result.add(item);
        } else {
          log(
            'ExperienceEntry.fromJson: skipping non-string entry in "$key" '
            '(unexpected type ${item.runtimeType})',
            name: 'ExperienceEntry',
          );
        }
      }
      return List<String>.unmodifiable(result);
    }

    return ExperienceEntry(
      role: readRequiredString('role'),
      organization: readRequiredString('organization'),
      period: readRequiredString('period'),
      summary: readRequiredString('summary'),
      highlights: readStringList('highlights'),
      tags: readStringList('tags'),
    );
  }

  /// Role, title or focus of the entry.
  final String role;

  /// Organization, context or setting the role happened in.
  final String organization;

  /// Timeframe or status of the entry (e.g. "Present", "Ongoing").
  final String period;

  /// Short summary of the work or learning.
  final String summary;

  /// Optional scannable highlights.
  final List<String> highlights;

  /// Tech or focus tags for the entry.
  final List<String> tags;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'role': role,
        'organization': organization,
        'period': period,
        'summary': summary,
        'highlights': highlights,
        'tags': tags,
      };
}
