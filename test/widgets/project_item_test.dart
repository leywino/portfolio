import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constant_colors.dart';
import 'package:personal_portfolio/ui/common/constant_strings.dart';
import 'package:personal_portfolio/ui/widgets/project_image.dart';
import 'package:personal_portfolio/ui/views/projects/widgets/project_detail_dialog.dart';
import 'package:personal_portfolio/ui/widgets/project_item.dart';
import 'package:personal_portfolio/model/project_item_data.dart';

import '../helpers/project_fixtures.dart';

const String _image = 'assets/images/led_zeppelin/led_zeppelin_1.webp';

Future<TestGesture> _hover(
  WidgetTester tester,
  Finder finder,
) async {
  final TestGesture gesture =
      await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(finder));
  return gesture;
}

void main() {
  testWidgets('ProjectItemSm renders, hovers and taps',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    int taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProjectItemSm(
              projectNumber: '01',
              title: 'Leywino Portfolio',
              subtitle: 'FLUTTER WEB',
              imageUrl: _image,
              containerColor: kPrimary,
              onTap: () => taps++,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Leywino Portfolio'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _hover(tester, find.text('Leywino Portfolio'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Leywino Portfolio'));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('ProjectItemLg renders, hovers and taps',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    int taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProjectItemLg(
            projectNumber: '01',
            title: 'Leywino Portfolio',
            subtitle: 'FLUTTER WEB',
            imageUrl: _image,
            containerColor: kPrimary,
            onTap: () => taps++,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Leywino Portfolio'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _hover(tester, find.text('Leywino Portfolio'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Leywino Portfolio'));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('ProjectItemSm handles missing media and metadata at 320px',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProjectItemSm(
              projectNumber: '01',
              title: 'No media',
              subtitle: '',
              imageUrl: '',
              containerColor: kPrimary,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('No media'), findsOneWidget);
    expect(find.text(ksPreviewUnavailable), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProjectItemSm survives large accessibility text at 320px',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.4),
          ),
          child: child ?? const SizedBox.shrink(),
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProjectItemSm(
              projectNumber: '01',
              title: 'A very long project title that wraps',
              subtitle: 'FLUTTER WEB / ANDROID / TOOLING',
              imageUrl: _image,
              containerColor: kPrimary,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.text('A very long project title that wraps'), findsOneWidget);
  });

  testWidgets('ProjectDetailDialog survives large text at 320px',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.4),
          ),
          child: child ?? const SizedBox.shrink(),
        ),
        home: Scaffold(
          body: ProjectDetailDialog(project: buildProjectItem()),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.text('Test Project'), findsOneWidget);
  });

  testWidgets('ProjectDetailDialog renders at a mobile size',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProjectDetailDialog(project: buildProjectItem()),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Test Project'), findsOneWidget);
    expect(find.text('Subtitle'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('project gallery selects thumbnails and steps with arrow keys',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final ProjectItemData project = ProjectItemData(
      title: 'Gallery Project',
      image: _image,
      coverUrl: '',
      subtitle: 'Three screens',
      portfolioDescription: 'Gallery test project.',
      platform: 'Flutter Web',
      category: 'Web',
      primaryColor: kPrimary,
      projectAssets: const <String>[
        _image,
        _image,
        _image,
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ProjectDetailDialog(project: project)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('01 / 03'), findsOneWidget);
    expect(find.byType(ProjectImage), findsNWidgets(4));

    await tester
        .tap(find.byKey(const ValueKey<String>('project-screen-thumb-2')));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('03 / 03'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('02 / 03'), findsOneWidget);
    expect(find.text(ksScreens), findsNothing);
  });
}
