import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_portfolio/data/asset_json_repository.dart';
import 'package:personal_portfolio/model/project_item_data.dart';
import 'package:personal_portfolio/ui/common/constant_strings.dart';
import 'package:personal_portfolio/ui/views/projects/projects_viewmodel.dart';

import '../helpers/project_fixtures.dart';

void main() {
  group('ProjectsViewModel', () {
    test('init creates the scroll controller and loads once', () async {
      final Completer<List<ProjectItemData>> completer =
          Completer<List<ProjectItemData>>();
      final StubProjectRepository repository =
          StubProjectRepository(() => completer.future);
      final ProjectsViewModel viewModel =
          ProjectsViewModel(repository: repository);

      viewModel.init();
      viewModel.init();

      expect(viewModel.isBusy, isTrue);
      expect(viewModel.scrollController, isNotNull);
      expect(repository.fetchCount, 1);

      completer.complete(<ProjectItemData>[buildProjectItem()]);
      await pumpEventQueue();

      expect(viewModel.isBusy, isFalse);
      expect(viewModel.projects, hasLength(1));
      expect(viewModel.projects.single.title, 'Test Project');
      expect(viewModel.errorMessage, isNull);
      expect(repository.fetchCount, 1);

      viewModel.dispose();
    });

    test('loadProjects toggles isBusy and stores the projects', () async {
      final Completer<List<ProjectItemData>> completer =
          Completer<List<ProjectItemData>>();
      final ProjectsViewModel viewModel = ProjectsViewModel(
        repository: StubProjectRepository(() => completer.future),
      );

      expect(viewModel.isBusy, isFalse);

      final Future<void> loading = viewModel.loadProjects();
      expect(viewModel.isBusy, isTrue);

      completer.complete(<ProjectItemData>[
        buildProjectItem(title: 'First'),
        buildProjectItem(title: 'Second'),
      ]);
      await loading;

      expect(viewModel.isBusy, isFalse);
      expect(
        viewModel.projects.map((ProjectItemData p) => p.title),
        <String>['First', 'Second'],
      );

      viewModel.dispose();
    });

    test('sets a friendly error when the repository throws', () async {
      final ProjectsViewModel viewModel = ProjectsViewModel(
        repository: StubProjectRepository(
          () async => throw const ContentLoadException(
            ContentFailure.malformedJson,
            source: 'assets/data/projects.json',
          ),
        ),
      );

      await viewModel.loadProjects();

      expect(viewModel.isBusy, isFalse);
      expect(viewModel.projects, isEmpty);
      expect(viewModel.errorMessage, ksProjectsErrorBody);
      // Internal exception text must never reach the visitor.
      expect(viewModel.errorMessage, isNot(contains('ContentLoadException')));
      expect(viewModel.errorMessage, isNot(contains('projects.json')));

      viewModel.dispose();
    });

    test('keeps unexpected failures distinct from content failures', () async {
      final ProjectsViewModel viewModel = ProjectsViewModel(
        repository: StubProjectRepository(
          () async => throw StateError('boom'),
        ),
      );

      await viewModel.loadProjects();

      expect(viewModel.errorMessage, ksProjectsErrorFallbackBody);
      expect(viewModel.errorMessage, isNot(contains('boom')));

      viewModel.dispose();
    });

    test('treats a valid empty collection as empty, not as an error', () async {
      final ProjectsViewModel viewModel = ProjectsViewModel(
        repository: StubProjectRepository(
          () async => const <ProjectItemData>[],
        ),
      );

      await viewModel.loadProjects();

      expect(viewModel.isBusy, isFalse);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.projects, isEmpty);
      expect(viewModel.categories, isEmpty);

      viewModel.dispose();
    });

    test('retry asks the repository again and reaches success', () async {
      int attempts = 0;
      final StubProjectRepository repository = StubProjectRepository(() async {
        attempts++;
        if (attempts == 1) {
          throw const ContentLoadException(
            ContentFailure.assetUnavailable,
            source: 'assets/data/projects.json',
          );
        }
        return <ProjectItemData>[buildProjectItem(title: 'Recovered')];
      });
      final ProjectsViewModel viewModel =
          ProjectsViewModel(repository: repository);

      await viewModel.loadProjects();
      expect(viewModel.errorMessage, isNotNull);
      expect(viewModel.isBusy, isFalse);

      // The error panel's retry calls loadProjects again.
      await viewModel.loadProjects();

      expect(repository.fetchCount, 2);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.projects.single.title, 'Recovered');
      expect(viewModel.isBusy, isFalse);

      viewModel.dispose();
    });

    test('clears projects that were loaded before a failed retry', () async {
      bool shouldFail = false;
      final ProjectsViewModel viewModel = ProjectsViewModel(
        repository: StubProjectRepository(() async {
          if (shouldFail) {
            throw const ContentLoadException(
              ContentFailure.malformedJson,
              source: 'assets/data/projects.json',
            );
          }
          return <ProjectItemData>[buildProjectItem()];
        }),
      );

      await viewModel.loadProjects();
      expect(viewModel.projects, hasLength(1));

      shouldFail = true;
      await viewModel.loadProjects();

      expect(viewModel.projects, isEmpty);
      expect(viewModel.visibleProjects, isEmpty);
      expect(viewModel.errorMessage, ksProjectsErrorBody);

      viewModel.dispose();
    });

    test('clears a previous error after a successful reload', () async {
      bool shouldFail = true;
      final ProjectsViewModel viewModel = ProjectsViewModel(
        repository: StubProjectRepository(() async {
          if (shouldFail) throw StateError('temporary failure');
          return <ProjectItemData>[buildProjectItem()];
        }),
      );

      await viewModel.loadProjects();
      expect(viewModel.errorMessage, ksProjectsErrorFallbackBody);

      shouldFail = false;
      await viewModel.loadProjects();

      expect(viewModel.errorMessage, isNull);
      expect(viewModel.projects, hasLength(1));

      viewModel.dispose();
    });

    test('dispose is safe and cleans up the scroll controller', () async {
      final ProjectsViewModel viewModel = ProjectsViewModel(
        repository: StubProjectRepository(
          () async => <ProjectItemData>[buildProjectItem()],
        ),
      );

      expect(viewModel.scrollController, isNull); // only init creates it

      viewModel.init();
      await pumpEventQueue();
      expect(viewModel.scrollController, isNotNull);
      expect(viewModel.isBusy, isFalse);

      viewModel.dispose();
      expect(viewModel.scrollController, isNull);

      // A second dispose must not throw, and loads after disposal are no-ops.
      expect(viewModel.dispose, returnsNormally);
      await viewModel.loadProjects();
      expect(viewModel.isBusy, isFalse);
    });

    test('disposing during an in-flight load does not notify listeners',
        () async {
      final Completer<List<ProjectItemData>> completer =
          Completer<List<ProjectItemData>>();
      final ProjectsViewModel viewModel = ProjectsViewModel(
        repository: StubProjectRepository(() => completer.future),
      );

      final Future<void> loading = viewModel.loadProjects();
      viewModel.dispose();
      completer.complete(<ProjectItemData>[buildProjectItem()]);

      await expectLater(loading, completes);
      expect(viewModel.projects, isEmpty);
    });
  });
}
