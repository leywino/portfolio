import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/projects/projects_viewmodel.dart';
import 'package:personal_portfolio/ui/views/projects/sections/projects_list_section.dart';
import 'package:personal_portfolio/ui/widgets/project_item.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../helpers/project_fixtures.dart';

const List<Size> _viewports = <Size>[
  Size(320, 800),
  Size(390, 844),
  Size(820, 1180),
  Size(1200, 900),
];

Future<void> _pumpSection(
  WidgetTester tester,
  ProjectsViewModel viewModel,
  Size size, {
  void Function()? verify,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: ProjectsListSection(viewModel: viewModel),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(seconds: 2));

    expect(tester.takeException(), isNull);

  verify?.call();

  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  setUpAll(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  for (final Size size in _viewports) {
    final String label = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('renders the project grid at $label',
        (WidgetTester tester) async {
      final ProjectsViewModel viewModel = ProjectsViewModel(
        repository: StubProjectRepository(
          () async => <ProjectItemData>[
            buildProjectItem(title: 'Alpha'),
            buildProjectItem(title: 'Beta'),
          ],
        ),
      );
      await viewModel.loadProjects();

      await _pumpSection(
        tester,
        viewModel,
        size,
        verify: () {
          expect(find.text(ksFeaturedProjects), findsOneWidget);
          expect(find.text('Alpha'), findsOneWidget);
          expect(find.text('Beta'), findsOneWidget);
          if (size.width < 600) {
            expect(find.byType(ProjectItemSm), findsNWidgets(2));
            expect(find.byType(ProjectItemLg), findsNothing);
          } else {
            expect(find.byType(ProjectItemLg), findsNWidgets(2));
            expect(find.byType(ProjectItemSm), findsNothing);
          }
        },
      );

      viewModel.dispose();
    });
  }

  testWidgets('shows the empty state when there are no projects',
      (WidgetTester tester) async {
    final ProjectsViewModel viewModel = ProjectsViewModel(
      repository: StubProjectRepository(
        () async => const <ProjectItemData>[],
      ),
    );
    await viewModel.loadProjects();

    await _pumpSection(
      tester,
      viewModel,
      const Size(390, 844),
      verify: () {
        expect(find.text(ksNoProjects), findsOneWidget);
        expect(find.byType(ProjectItemSm), findsNothing);
      },
    );

    viewModel.dispose();
  });

  testWidgets('shows the error state when loading fails',
      (WidgetTester tester) async {
    final ProjectsViewModel viewModel = ProjectsViewModel(
      repository: StubProjectRepository(
        () async => throw StateError('projects unavailable'),
      ),
    );
    await viewModel.loadProjects();

    await _pumpSection(
      tester,
      viewModel,
      const Size(390, 844),
      verify: () {
        expect(find.textContaining('projects unavailable'), findsOneWidget);
        expect(find.byType(ProjectItemSm), findsNothing);
      },
    );

    viewModel.dispose();
  });
}
