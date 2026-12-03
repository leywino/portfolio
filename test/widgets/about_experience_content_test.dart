import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/model/experience_model.dart';
import 'package:personal_portfolio/ui/common/constant_strings.dart';
import 'package:personal_portfolio/ui/views/about/widgets/about_content.dart';
import 'package:personal_portfolio/ui/views/experience/widgets/experience_content.dart';
import 'package:visibility_detector/visibility_detector.dart';

Widget _host(Widget child, Size size) {
  return MediaQuery(
    data: MediaQueryData(size: size, devicePixelRatio: 1.0),
    child: Builder(
      builder: (BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: context.theme(),
        home: child,
      ),
    ),
  );
}

void main() {
  setUp(() =>
      VisibilityDetectorController.instance.updateInterval = Duration.zero);

  testWidgets('about page groups the core stack without inventing skills',
      (WidgetTester tester) async {
    const Size size = Size(1280, 1600);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_host(const AboutContent(), size));
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('LANGUAGES'), findsOneWidget);
    expect(find.text('FRAMEWORK'), findsOneWidget);
    expect(find.text('PLATFORM & TOOLING'), findsOneWidget);
    for (final String skill in <String>[
      'Dart',
      'Kotlin',
      'Java',
      'Python',
      'Flutter',
      'Android SDK',
      'Git',
    ]) {
      expect(find.text(skill), findsOneWidget);
    }
    expect(find.text(ksAboutCtaTitle.toUpperCase()), findsOneWidget);
  });

  testWidgets('experience entry exposes period, role, highlights and stack',
      (WidgetTester tester) async {
    const Size size = Size(1280, 1400);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const ExperienceEntry entry = ExperienceEntry(
      role: 'Flutter Developer',
      organization: 'Independent',
      period: 'Ongoing',
      summary: 'Building and maintaining Flutter apps.',
      highlights: <String>['Shipped a widget test suite.'],
      tags: <String>['Flutter', 'Testing'],
    );

    await tester.pumpWidget(
      _host(
        const ExperienceContent(experiences: <ExperienceEntry>[entry]),
        size,
      ),
    );
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('ONGOING'), findsOneWidget);
    expect(find.text('Flutter Developer'), findsOneWidget);
    expect(find.text('Independent'), findsOneWidget);
    expect(find.text('Shipped a widget test suite.'), findsOneWidget);
    expect(find.text('Flutter'), findsOneWidget);
    expect(find.text('Testing'), findsOneWidget);
    expect(find.text(ksExperienceCtaTitle), findsOneWidget);
  });

  testWidgets('experience content shows a loading state',
      (WidgetTester tester) async {
    const Size size = Size(1280, 1400);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _host(
        const ExperienceContent(
          experiences: <ExperienceEntry>[],
          isBusy: true,
        ),
        size,
      ),
    );
    await tester.pump();

    expect(find.text(ksLoadingExperience), findsOneWidget);
    expect(find.text(ksExperienceCtaTitle), findsOneWidget);
  });

  testWidgets('experience content shows an empty state with the CTA',
      (WidgetTester tester) async {
    const Size size = Size(1280, 1400);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _host(
        const ExperienceContent(experiences: <ExperienceEntry>[]),
        size,
      ),
    );
    await tester.pump();

    expect(find.text(ksNoExperience), findsOneWidget);
    expect(find.text(ksExperienceCtaTitle), findsOneWidget);
  });

  testWidgets('experience content shows an error state and retries',
      (WidgetTester tester) async {
    const Size size = Size(1280, 1400);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    int retries = 0;

    await tester.pumpWidget(
      _host(
        ExperienceContent(
          experiences: const <ExperienceEntry>[],
          errorMessage: ksExperienceErrorBody,
          onRetry: () => retries++,
        ),
        size,
      ),
    );
    await tester.pump();

    expect(find.text(ksExperienceErrorTitle), findsOneWidget);
    expect(find.text(ksExperienceErrorBody), findsOneWidget);
    expect(find.text(ksExperienceCtaTitle), findsOneWidget);

    await tester.tap(find.text(ksRetry));
    await tester.pump();

    expect(retries, 1);
  });
}
