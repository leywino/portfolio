import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/data/asset_json_repository.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/projects/projects_viewmodel.dart';
import 'package:personal_portfolio/ui/views/projects/sections/projects_list_section.dart';
import 'package:personal_portfolio/ui/widgets/project_item.dart';
import 'package:personal_portfolio/model/project_item_data.dart';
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
  Future<void> Function()? verify,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          // Mirrors the reactive Stacked view so filter taps rebuild.
          child: ListenableBuilder(
            listenable: viewModel,
            builder: (BuildContext context, Widget? child) =>
                ProjectsListSection(viewModel: viewModel),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(seconds: 2));

  expect(tester.takeException(), isNull);

  await verify?.call();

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
        verify: () async {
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

  testWidgets('filters by category and restores all projects',
      (WidgetTester tester) async {
    final ProjectsViewModel viewModel = ProjectsViewModel(
      repository: StubProjectRepository(
        () async => <ProjectItemData>[
          buildProjectItem(title: 'Alpha', category: 'Web'),
          buildProjectItem(title: 'Beta', category: 'Mobile'),
        ],
      ),
    );
    await viewModel.loadProjects();

    await _pumpSection(
      tester,
      viewModel,
      const Size(390, 844),
      verify: () async {
        expect(find.text('ALL'), findsOneWidget);
        // Category labels also appear as badges on the cards.
        expect(find.text('WEB'), findsAtLeastNWidgets(1));
        expect(find.text('MOBILE'), findsAtLeastNWidgets(1));

        await tester.tap(find.text('MOBILE').first);
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.text('Alpha'), findsNothing);
        expect(find.text('Beta'), findsOneWidget);
        expect(viewModel.selectedCategory, 'Mobile');

        await tester.tap(find.text('ALL'));
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.text('Alpha'), findsOneWidget);
        expect(find.text('Beta'), findsOneWidget);
        expect(viewModel.selectedCategory, isNull);
      },
    );

    viewModel.dispose();
  });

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
      verify: () async {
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
        () async => throw const ContentLoadException(
          ContentFailure.assetUnavailable,
          source: 'assets/data/projects.json',
        ),
      ),
    );
    await viewModel.loadProjects();

    await _pumpSection(
      tester,
      viewModel,
      const Size(390, 844),
      verify: () async {
        // Friendly copy and a retry, never the raw exception text.
        expect(find.text(ksProjectsErrorBody), findsOneWidget);
        expect(find.textContaining('projects unavailable'), findsNothing);
        expect(find.text(ksRetry), findsOneWidget);
        expect(find.byType(ProjectItemSm), findsNothing);
      },
    );

    viewModel.dispose();
  });

  testWidgets('renders every project as a full-width feature card',
      (WidgetTester tester) async {
    final ProjectsViewModel viewModel = ProjectsViewModel(
      repository: StubProjectRepository(
        () async => <ProjectItemData>[
          buildProjectItem(title: 'Alpha', category: 'Web'),
          buildProjectItem(title: 'Beta', category: 'Mobile'),
          buildProjectItem(title: 'Gamma', category: 'Personal'),
        ],
      ),
    );
    await viewModel.loadProjects();

    await _pumpSection(
      tester,
      viewModel,
      const Size(1200, 900),
      verify: () async {
        final Finder cards = find.byType(ProjectItemLg);
        expect(cards, findsNWidgets(3));
        expect(find.byType(ProjectItemSm), findsNothing);

        final double fullWidth = tester.getSize(cards.first).width;
        for (final ProjectItemLg card
            in tester.widgetList<ProjectItemLg>(cards)) {
          expect(card.wide, isTrue);
        }
        for (int index = 1; index < 3; index++) {
          expect(tester.getSize(cards.at(index)).width, fullWidth);
        }
      },
    );

    viewModel.dispose();
  });
}
