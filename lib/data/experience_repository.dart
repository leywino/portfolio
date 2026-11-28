import 'package:personal_portfolio/data/asset_json_repository.dart';
import 'package:personal_portfolio/model/experience_model.dart';

/// Loads the experience timeline entries.
class ExperienceRepository extends AssetJsonRepository<ExperienceEntry> {
  ExperienceRepository({
    super.bundle,
    super.assetPath = defaultAssetPath,
    super.remoteUrl,
    super.httpClient,
  });

  static const String defaultAssetPath = 'assets/data/experience.json';

  /// Drops cached entries shared by every [ExperienceRepository] instance.
  static void clearCache() => AssetJsonRepository.clearAllCaches();

  @override
  ExperienceEntry mapEntry(Map<String, dynamic> json) =>
      ExperienceEntry.fromJson(json);

  /// Every timeline entry, in file order.
  ///
  /// Throws [ContentLoadException] when the source is missing, malformed or
  /// wrongly shaped, so the page can show its error state with a retry.
  Future<List<ExperienceEntry>> fetchExperiences() => fetchAll();
}
