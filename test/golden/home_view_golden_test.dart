@Tags(<String>['golden'])
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:personal_portfolio/app/app.locator.dart';
import 'package:personal_portfolio/app/app.router.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/views/home/home_view.dart';
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  setUpAll(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    return setupLocator(stackedRouter: stackedRouter);
  });
  tearDownAll(() => locator.reset());

  testGoldens('HomeView - default state', (tester) async {
    await loadAppFonts();

    await tester.binding.setSurfaceSize(const Size(1920, 1080));
    tester.view.devicePixelRatio = 1.0;

    // Use the real app theme so the baseline renders the actual palette
    // instead of Material's default light background.
    await tester.pumpWidget(
      Builder(
        builder: (BuildContext context) => MediaQuery(
          data: const MediaQueryData(
            size: Size(1920, 1080),
            devicePixelRatio: 1.0,
          ),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: context.theme(),
            home: const HomeView(),
          ),
        ),
      ),
    );

    // Capture the settled hero (including the completed typewriter) rather
    // than an arbitrary mid-animation frame.
    await tester.pump(const Duration(seconds: 3));

    await screenMatchesGolden(tester, 'home_view_default');
  });
}
