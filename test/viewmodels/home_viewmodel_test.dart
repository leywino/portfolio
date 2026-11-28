import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_portfolio/ui/views/home/home_viewmodel.dart';
import 'package:personal_portfolio/model/project_item_data.dart';

import '../helpers/project_fixtures.dart';

void main() {
  group('HomeViewModel', () {
    test('init loads a curated selection only once', () async {
      final StubProjectRepository repository = StubProjectRepository(
        () async => <ProjectItemData>[
          buildProjectItem(title: 'One'),
          buildProjectItem(title: 'Two'),
          buildProjectItem(title: 'Three'),
          buildProjectItem(title: 'Four'),
        ],
      );
      final HomeViewModel model = HomeViewModel(projectRepository: repository);

      model.init();
      await Future<void>.delayed(Duration.zero);

      expect(model.featuredProjects.length, 3);
      expect(model.featuredProjects.first.title, 'One');
      expect(model.isLoadingFeatured, isFalse);

      model.init();
      expect(repository.fetchCount, 1);
      model.dispose();
    });

    test('loads the scroll controller on init', () {
      final HomeViewModel model = HomeViewModel(
        projectRepository: StubProjectRepository(
          () async => const <ProjectItemData>[],
        ),
      );

      model.init();
      expect(model.scrollController, isNotNull);
      model.dispose();
    });

    test('disposing during an in-flight load does not notify listeners',
        () async {
      final Completer<List<ProjectItemData>> completer =
          Completer<List<ProjectItemData>>();
      final HomeViewModel model = HomeViewModel(
        projectRepository: StubProjectRepository(() => completer.future),
      );

      model.init();
      model.dispose();
      completer.complete(<ProjectItemData>[buildProjectItem()]);
      await Future<void>.delayed(Duration.zero);

      expect(model.featuredProjects, isEmpty);
    });

    test('dispose is safe to call repeatedly', () {
      final HomeViewModel model = HomeViewModel(
        projectRepository: StubProjectRepository(
          () async => const <ProjectItemData>[],
        ),
      );

      model.init();
      model.dispose();
      expect(model.dispose, returnsNormally);
    });
  });
}
