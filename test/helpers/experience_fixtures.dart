import 'package:personal_portfolio/data/experience_repository.dart';
import 'package:personal_portfolio/model/experience_model.dart';

/// A complete, valid payload matching the shape of `experience.json`.
Map<String, dynamic> validExperienceJson() => <String, dynamic>{
      'role': 'Flutter Developer',
      'organization': 'Resolute India · Aluva, Kerala',
      'period': 'Nov 2023 – Mar 2025',
      'summary': 'Android-focused Flutter developer on production apps.',
      'highlights': <String>[
        'Built custom Flutter plugins in Kotlin.',
        'Reduced app start-up time by 20%.',
      ],
      'tags': <String>['Flutter', 'Kotlin', 'Bloc'],
    };

/// An [ExperienceRepository] whose result is supplied by the test.
class StubExperienceRepository extends ExperienceRepository {
  StubExperienceRepository(this.onFetch);

  final Future<List<ExperienceEntry>> Function() onFetch;
  int fetchCount = 0;

  @override
  Future<List<ExperienceEntry>> fetchExperiences() {
    fetchCount++;
    return onFetch();
  }
}

/// Minimal [ExperienceEntry] for tests that do not care about JSON.
ExperienceEntry buildExperienceEntry({
  String role = 'Test Role',
  String organization = 'Test Organization',
  String period = 'Ongoing',
  String summary = 'Test summary.',
}) {
  return ExperienceEntry(
    role: role,
    organization: organization,
    period: period,
    summary: summary,
    highlights: const <String>['Highlight one.'],
    tags: const <String>['Flutter'],
  );
}
