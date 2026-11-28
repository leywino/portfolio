import 'package:personal_portfolio/data/asset_json_repository.dart';
import 'package:personal_portfolio/model/project_item_data.dart';

/// Loads the project case studies.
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

  /// Every configured project, in file order. Throws on load failures.
  Future<List<ProjectItemData>> fetchProjects() => fetchAll();
}
