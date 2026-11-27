import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/views/about/about_view.dart';
import 'package:personal_portfolio/ui/views/contact/contact_view.dart';
import 'package:personal_portfolio/ui/views/experience/experience_view.dart';
import 'package:personal_portfolio/ui/views/home/home_view.dart';
import 'package:personal_portfolio/ui/views/projects/projects_view.dart';
import 'package:personal_portfolio/ui/views/unknown/unknown_view.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// A viewport plus the accessibility text scale it should survive.
class _Scenario {
  const _Scenario(this.size, this.textScale, this.label);

  final Size size;
  final double textScale;
  final String label;
}

const List<_Scenario> _scenarios = <_Scenario>[
  _Scenario(Size(320, 568), 1.0, 'narrow phone'),
  _Scenario(Size(320, 568), 1.3, 'narrow phone / large text'),
  _Scenario(Size(320, 568), 2.0, 'narrow phone / 200% text'),
  _Scenario(Size(360, 800), 1.0, 'small phone'),
  _Scenario(Size(390, 844), 1.0, 'phone'),
  _Scenario(Size(390, 844), 1.3, 'phone / large text'),
  _Scenario(Size(390, 844), 2.0, 'phone / 200% text'),
  _Scenario(Size(430, 932), 1.0, 'large phone'),
  _Scenario(Size(600, 960), 1.0, 'small tablet'),
  _Scenario(Size(768, 1024), 1.0, 'tablet'),
  _Scenario(Size(820, 1180), 1.3, 'tablet / large text'),
  _Scenario(Size(950, 900), 1.0, 'small desktop'),
  _Scenario(Size(1280, 800), 1.0, 'desktop'),
  _Scenario(Size(1440, 900), 1.0, 'wide desktop'),
  _Scenario(Size(1920, 1080), 1.0, 'large desktop'),
  _Scenario(Size(844, 390), 1.0, 'short landscape'),
  _Scenario(Size(844, 390), 1.3, 'short landscape / large text'),
  _Scenario(Size(844, 390), 2.0, 'short landscape / 200% text'),
];

const List<Widget> _views = <Widget>[
  HomeView(),
  AboutView(),
  ExperienceView(),
  ContactView(),
  ProjectsView(),
  UnknownView(),
];

String _viewName(Widget view) {
  final String raw = view.runtimeType.toString();
  return raw.endsWith('View') ? raw.substring(0, raw.length - 4) : raw;
}

Future<void> _pumpScenario(
  WidgetTester tester,
  Widget view,
  _Scenario scenario,
) async {
  tester.view.physicalSize = scenario.size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      builder: (BuildContext context, Widget? child) {
        final MediaQueryData data = MediaQuery.of(context);
        return MediaQuery(
          data: data.copyWith(
            size: scenario.size,
            textScaler: TextScaler.linear(scenario.textScale),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: view,
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(seconds: 2));

  // Any RenderFlex overflow, unbounded-height assertion or image failure is
  // reported through the exception channel while the view is mounted.
  expect(
    tester.takeException(),
    isNull,
    reason: '${_viewName(view)} overflowed on ${scenario.label}',
  );

  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  setUpAll(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  for (final _Scenario scenario in _scenarios) {
    testWidgets('every view lays out on ${scenario.label}', (
      WidgetTester tester,
    ) async {
      for (final Widget view in _views) {
        await _pumpScenario(tester, view, scenario);
      }
    });
  }
}
