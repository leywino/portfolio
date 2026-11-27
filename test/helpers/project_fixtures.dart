import 'package:personal_portfolio/data/project_repository.dart';
import 'package:personal_portfolio/ui/common/constant_colors.dart';
import 'package:personal_portfolio/ui/widgets/project_item.dart';

/// A complete, valid payload matching the shape of `projects.json`.
Map<String, dynamic> validProjectJson() => <String, dynamic>{
      'title': 'Leywino Portfolio',
      'image': 'assets/images/led_zeppelin/led_zeppelin_1.webp',
      'coverUrl': 'https://example.com/covers/portfolio.png',
      'subtitle': 'Personal portfolio website',
      'portfolioDescription': 'A responsive Flutter web portfolio.',
      'platform': 'Flutter Web',
      'category': 'Web',
      'primaryColor': '#56595B',
      'navTitleColor': '#9E9E9E',
      'navSelectedTitleColor': '#000000',
      'appLogoColor': '#000000',
      'designer': null,
      'projectAssets': <String>[
        'assets/images/led_zeppelin/led_zeppelin_1.webp',
      ],
      'imageSize': 200.0,
      'technologyUsed': 'Flutter, Dart',
      'isPublic': true,
      'hasBeenReleased': true,
      'gitHubUrl': 'https://github.com/leywino',
      'isOnPlayStore': false,
      'playStoreUrl': '',
      'isLive': true,
      'webUrl': 'https://example.com',
    };

/// A [ProjectRepository] whose result is supplied by the test.
class StubProjectRepository extends ProjectRepository {
  StubProjectRepository(this.onFetch);

  final Future<List<ProjectItemData>> Function() onFetch;
  int fetchCount = 0;

  @override
  Future<List<ProjectItemData>> fetchProjects() {
    fetchCount++;
    return onFetch();
  }
}

/// Minimal [ProjectItemData] for tests that do not care about JSON.
ProjectItemData buildProjectItem({
  String title = 'Test Project',
  String category = 'Web',
}) {
  return ProjectItemData(
    title: title,
    image: 'assets/images/led_zeppelin/led_zeppelin_1.webp',
    coverUrl: '',
    subtitle: 'Subtitle',
    portfolioDescription: 'Description',
    platform: 'Flutter Web',
    category: category,
    primaryColor: kPrimary,
  );
}
