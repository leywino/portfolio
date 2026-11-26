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
}
