@Tags(<String>['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/app/app.locator.dart';
import 'package:personal_portfolio/app/app.router.dart';
import 'package:personal_portfolio/data/experience_repository.dart';
import 'package:personal_portfolio/data/project_repository.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/model/project_item_data.dart';
import 'package:personal_portfolio/ui/views/contact/contact_view.dart';
import 'package:personal_portfolio/ui/views/experience/experience_view.dart';
import 'package:personal_portfolio/ui/views/home/home_view.dart';
import 'package:personal_portfolio/ui/views/projects/projects_view.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Phone and desktop widths taken from the responsive breakpoints used by
/// `ScreenTypeLayout` (mobile < 600, desktop >= 1200).
const Size _phone = Size(390, 844);
const Size _desktop = Size(1440, 900);

Widget _app(Widget view, Size size) {
  return Builder(
    builder: (BuildContext context) => MediaQuery(
      data: MediaQueryData(size: size, devicePixelRatio: 1.0),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: context.theme(),
        home: view,
      ),
    ),
  );
}

/// Decodes the bundled project artwork before the screenshot so a baseline
/// never captures a half-loaded image or an animated placeholder.
Future<void> _precacheProjectArtwork(WidgetTester tester) async {
  final Element element = tester.element(find.byType(Scaffold).first);
  await tester.runAsync(() async {
    final List<ProjectItemData> projects =
        await ProjectRepository().fetchProjects();
    for (final ProjectItemData project in projects) {
      for (final String asset in <String>[
        project.image,
        ...project.projectAssets,
      ]) {
        if (asset.isEmpty || asset.startsWith('http')) continue;
        try {
          await precacheImage(AssetImage(asset), element);
        } catch (_) {
          // A missing artwork is covered by repository tests; the card shows
          // its fallback here instead of failing the golden.
        }
      }
    }
  });
}

Future<void> _expectMatchesGolden(
  WidgetTester tester,
  Widget view,
  Size size,
  String goldenName,
) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(_app(view, size));
  await tester.pump();
  // Entrance animations (heading reveal, typewriter) have finished by now.
  await tester.pump(const Duration(seconds: 3));
  await _precacheProjectArtwork(tester);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));

  // The projects page header runs a deliberately continuous scroll-affordance
  // animation, so golden_toolkit's pumpAndSettle would never return. Pump one
  // deterministic frame instead.
  await screenMatchesGolden(
    tester,
    goldenName,
    customPump: (WidgetTester inner) async {
      await inner.pump(const Duration(milliseconds: 200));
    },
  );
}

void main() {
  setUpAll(() async {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    // Warm the shared content cache so every page renders its data on the first
    // frame instead of a loading panel.
    await ProjectRepository().fetchProjects();
    await ExperienceRepository().fetchExperiences();
    await setupLocator(stackedRouter: stackedRouter);
  });

  tearDownAll(() {
    ProjectRepository.clearCache();
    ExperienceRepository.clearCache();
    return locator.reset();
  });

  group('desktop', () {
    testGoldens('HomeView', (WidgetTester tester) async {
      await loadAppFonts();
      await _expectMatchesGolden(
        tester,
        const HomeView(),
        _desktop,
        'home_view_desktop',
      );
    });

    testGoldens('ProjectsView', (WidgetTester tester) async {
      await loadAppFonts();
      await _expectMatchesGolden(
        tester,
        const ProjectsView(),
        _desktop,
        'projects_view_desktop',
      );
    });

    testGoldens('ExperienceView', (WidgetTester tester) async {
      await loadAppFonts();
      await _expectMatchesGolden(
        tester,
        const ExperienceView(),
        _desktop,
        'experience_view_desktop',
      );
    });

    testGoldens('ContactView', (WidgetTester tester) async {
      await loadAppFonts();
      await _expectMatchesGolden(
        tester,
        const ContactView(),
        _desktop,
        'contact_view_desktop',
      );
    });
  });

  group('mobile', () {
    testGoldens('HomeView', (WidgetTester tester) async {
      await loadAppFonts();
      await _expectMatchesGolden(
        tester,
        const HomeView(),
        _phone,
        'home_view_mobile',
      );
    });

    testGoldens('ProjectsView', (WidgetTester tester) async {
      await loadAppFonts();
      await _expectMatchesGolden(
        tester,
        const ProjectsView(),
        _phone,
        'projects_view_mobile',
      );
    });

    testGoldens('ExperienceView', (WidgetTester tester) async {
      await loadAppFonts();
      await _expectMatchesGolden(
        tester,
        const ExperienceView(),
        _phone,
        'experience_view_mobile',
      );
    });

    testGoldens('ContactView', (WidgetTester tester) async {
      await loadAppFonts();
      await _expectMatchesGolden(
        tester,
        const ContactView(),
        _phone,
        'contact_view_mobile',
      );
    });
  });
}
