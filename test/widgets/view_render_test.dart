import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/about/about_view.dart';
import 'package:personal_portfolio/ui/views/contact/contact_view.dart';
import 'package:personal_portfolio/ui/views/experience/experience_view.dart';
import 'package:personal_portfolio/ui/views/home/home_view.dart';
import 'package:personal_portfolio/ui/views/projects/projects_view.dart';
import 'package:visibility_detector/visibility_detector.dart';

const List<Size> _viewports = <Size>[
  Size(390, 844),
  Size(1200, 900),
];

/// Pumps [view] at [size], lets entrance animations run, invokes [verify]
/// while mounted, then unmounts so controllers and timers are disposed.
Future<void> _pumpView(
  WidgetTester tester,
  Widget view,
  Size size, {
  void Function()? verify,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(MaterialApp(home: view));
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
    // Avoid the real timer that VisibilityDetector normally schedules.
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  for (final Size size in _viewports) {
    final String label = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('HomeView renders at $label', (WidgetTester tester) async {
      await _pumpView(
        tester,
        const HomeView(),
        size,
        verify: () => expect(find.text(ksHiMyNameIs), findsOneWidget),
      );
    });

    testWidgets('AboutView renders at $label', (WidgetTester tester) async {
      await _pumpView(
        tester,
        const AboutView(),
        size,
        verify: () => expect(find.text(ksAboutMe), findsWidgets),
      );
    });

    testWidgets('ExperienceView renders at $label',
        (WidgetTester tester) async {
      await _pumpView(
        tester,
        const ExperienceView(),
        size,
        verify: () => expect(find.text(ksExperienceTitle), findsWidgets),
      );
    });

    testWidgets('ContactView renders at $label', (WidgetTester tester) async {
      await _pumpView(
        tester,
        const ContactView(),
        size,
        verify: () => expect(find.text(ksWorkingTogether), findsWidgets),
      );
    });

    testWidgets('ProjectsView renders its page header at $label',
        (WidgetTester tester) async {
      await _pumpView(
        tester,
        const ProjectsView(),
        size,
        verify: () {
          expect(find.text(ksProjects), findsWidgets);
          expect(find.text(ksFeaturedProjects), findsOneWidget);
        },
      );
    });
  }
}
