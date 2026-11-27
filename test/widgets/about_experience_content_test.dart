import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/model/experience_model.dart';
import 'package:personal_portfolio/ui/common/constant_strings.dart';
import 'package:personal_portfolio/ui/views/about/widgets/about_content.dart';
import 'package:personal_portfolio/ui/views/experience/widgets/experience_content.dart';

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
      'Python',
      'Flutter',
      'Android',
      'Linux',
      'Git & CI',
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
}
