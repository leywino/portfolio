import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/theme_ex.dart';
import 'package:personal_portfolio/ui/common/constant_strings.dart';
import 'package:personal_portfolio/ui/views/home/home_viewmodel.dart';
import 'package:personal_portfolio/ui/views/home/sections/featured_work_section.dart';
import 'package:personal_portfolio/model/project_item_data.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../helpers/project_fixtures.dart';

void main() {
  setUp(() =>
      VisibilityDetectorController.instance.updateInterval = Duration.zero);

  group('FeaturedWorkSection', () {
    testWidgets('renders the curated projects from the repository',
        (WidgetTester tester) async {
      final StubProjectRepository repository = StubProjectRepository(
        () async => <ProjectItemData>[
          buildProjectItem(title: 'AnimeTint'),
          buildProjectItem(title: 'WakePoint'),
          buildProjectItem(title: 'Almanac'),
          buildProjectItem(title: 'Not featured'),
        ],
      );
      final HomeViewModel viewModel =
          HomeViewModel(projectRepository: repository)..init();
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: portfolioTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: FeaturedWorkSection(viewModel: viewModel),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(ksHomeWorkTitle), findsOneWidget);
      expect(find.text('AnimeTint'), findsOneWidget);
      expect(find.text('WakePoint'), findsOneWidget);
      expect(find.text('Almanac'), findsOneWidget);
      expect(find.text('Not featured'), findsNothing);

      await tester.ensureVisible(find.text('AnimeTint'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AnimeTint'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
    });

    testWidgets('stays out of the page when there is no project data',
        (WidgetTester tester) async {
      final HomeViewModel viewModel = HomeViewModel(
        projectRepository: StubProjectRepository(
          () async => const <ProjectItemData>[],
        ),
      )..init();
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: portfolioTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: FeaturedWorkSection(viewModel: viewModel),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(ksHomeWorkTitle), findsNothing);
    });
  });
}
