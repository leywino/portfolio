import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_portfolio/ui/views/projects/projects_viewmodel.dart';
import 'package:personal_portfolio/ui/widgets/project_item.dart';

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

    test('sets errorMessage when the repository throws', () async {
      final ProjectsViewModel viewModel = ProjectsViewModel(
        repository: StubProjectRepository(
          () async => throw StateError('boom'),
        ),
      );

      await viewModel.loadProjects();

      expect(viewModel.isBusy, isFalse);
      expect(viewModel.projects, isEmpty);
      expect(viewModel.errorMessage, contains('boom'));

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
      expect(viewModel.errorMessage, contains('temporary failure'));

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
