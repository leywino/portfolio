import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/menu.dart';

void main() {
  testWidgets('MenuPage renders menu entries and handles hover and taps',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final AnimationController controller = AnimationController(
      vsync: const TestVSync(),
      duration: const Duration(milliseconds: 300),
      value: 1,
    );
    addTearDown(controller.dispose);

    int tappedIndex = -1;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MenuPage(
            animation: controller,
            onMenuItemTapped: (int index) => tappedIndex = index,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    for (final String label in ksMenu.map((item) => item.label)) {
      expect(find.text(label), findsOneWidget);
    }
    expect(tester.takeException(), isNull);

    final String firstLabel = ksMenu.first.label;
    final TestGesture gesture =
        await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.text(firstLabel)));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text(firstLabel));
    await tester.pump();
    expect(tappedIndex, 0);

    // Unmount while the menu is open; controllers must be disposed cleanly.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 400));
  });

  testWidgets('Escape dismisses an open menu from the keyboard', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final AnimationController controller = AnimationController(
      vsync: const TestVSync(),
      duration: const Duration(milliseconds: 300),
      value: 1,
    );
    addTearDown(controller.dispose);
    final FocusNode focusNode = FocusNode(debugLabel: 'test menu');
    addTearDown(focusNode.dispose);

    int dismissals = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MenuPage(
            animation: controller,
            onMenuItemTapped: (_) {},
            focusNode: focusNode,
            onDismiss: () => dismissals++,
          ),
        ),
      ),
    );
    await tester.pump();

    focusNode.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);

    expect(dismissals, 1);
  });
}
