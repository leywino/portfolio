import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/widgets/typewriter_text.dart';

void main() {
  testWidgets('caret is hidden after the text finishes typing',
      (WidgetTester tester) async {
    final AnimationController controller = AnimationController(
      vsync: const TestVSync(),
      duration: const Duration(milliseconds: 300),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TypewriterText(
            controller: controller,
            text: 'Muhammad Arshad',
            style: const TextStyle(fontSize: 20),
            typingFraction: 0.5,
          ),
        ),
      ),
    );

    controller.forward();
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);

    // Finish typing, then let the caret's fade-out play through.
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 300));

    final AnimatedOpacity caret = tester.widget<AnimatedOpacity>(
      find.descendant(
        of: find.byType(TypewriterText),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(caret.opacity, 0);

    // Unmount while the blink controller still exists; it must dispose cleanly.
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('completed controller starts without a blinking caret',
      (WidgetTester tester) async {
    final AnimationController controller = AnimationController(
      vsync: const TestVSync(),
      duration: const Duration(milliseconds: 300),
      value: 1,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TypewriterText(
            controller: controller,
            text: 'Muhammad Arshad',
            style: const TextStyle(fontSize: 20),
            typingFraction: 0.6,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    final AnimatedOpacity caret = tester.widget<AnimatedOpacity>(
      find.descendant(
        of: find.byType(TypewriterText),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(caret.opacity, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion renders the full text without a caret',
      (WidgetTester tester) async {
    final AnimationController controller = AnimationController(
      vsync: const TestVSync(),
      duration: const Duration(milliseconds: 300),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: TypewriterText(
              controller: controller,
              text: 'Muhammad Arshad',
              style: const TextStyle(fontSize: 20),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Muhammad Arshad'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(TypewriterText),
        matching: find.byType(AnimatedOpacity),
      ),
      findsNothing,
    );
  });
}
