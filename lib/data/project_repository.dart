import 'package:personal_portfolio/data/asset_json_repository.dart';
import 'package:personal_portfolio/model/project_item_data.dart';

/// Loads the project case studies that drive the home page, the projects grid
/// and the case-study dialog.
class ProjectRepository extends AssetJsonRepository<ProjectItemData> {
  ProjectRepository({
    super.bundle,
    super.assetPath = defaultAssetPath,
    super.remoteUrl,
    super.httpClient,
  });

  static const String defaultAssetPath = 'assets/data/projects.json';

  /// Drops cached entries shared by every [ProjectRepository] instance.
  static void clearCache() => AssetJsonRepository.clearAllCaches();

  @override
  ProjectItemData mapEntry(Map<String, dynamic> json) =>
      ProjectItemData.fromJson(json);

  /// Every configured project, in file order.
  ///
  /// Throws [ContentLoadException] when the source is missing, malformed or
  /// wrongly shaped, so the page can show its error state instead of claiming
  /// there is no work to show.
  Future<List<ProjectItemData>> fetchProjects() => fetchAll();
}
