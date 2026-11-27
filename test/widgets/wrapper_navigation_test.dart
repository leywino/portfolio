import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/wrapper.dart';
import 'package:personal_portfolio/ui/widgets/custom_page_transition.dart';

void main() {
  testWidgets(
      'menu tap starts the wipe immediately instead of waiting for the menu',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Wrapper(
            page: const SizedBox.expand(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Open the menu so its items are on screen and tappable.
    await tester.tap(find.byIcon(Icons.menu_outlined));
    await tester.pumpAndSettle();

    double wipeCoverHeight() {
      final Iterable<ColoredBox> boxes = tester
          .widgetList<ColoredBox>(find.descendant(
            of: find.byType(CustomPageTransition),
            matching: find.byType(ColoredBox),
          ))
          .where((ColoredBox box) => box.color == kGold);
      return boxes.isEmpty
          ? 0
          : tester.getSize(find.byWidget(boxes.first)).height;
    }

    expect(wipeCoverHeight(), 0.0);

    await tester.tap(find.text('Projects'));
    // A single frame plus a short pump: the menu reverse lasts 500ms, so a
    // wipe that had only started after the menu closed would still be at zero.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(wipeCoverHeight(), greaterThan(0),
        reason:
            'the sector wipe should start on the tap, overlapping the menu close');

    // Let the transition finish so no controller is left mid-flight.
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
  });

  testWidgets('Escape closes the menu and restores focus to its button', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Wrapper(page: const SizedBox.expand())),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu_outlined));
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'Main menu');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.menu_outlined), findsOneWidget);
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'Menu button');
  });
}
