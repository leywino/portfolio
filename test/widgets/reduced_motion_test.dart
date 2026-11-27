import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/wrapper.dart';
import 'package:personal_portfolio/ui/widgets/animated_slide_box.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';

Widget _reducedMotionApp(
  Widget child, {
  Size size = const Size(390, 800),
  bool accessibleNavigation = false,
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: size,
      disableAnimations: true,
      accessibleNavigation: accessibleNavigation,
    ),
    child: MaterialApp(home: Scaffold(body: child)),
  );
}

void main() {
  testWidgets('text reveal skips its cover box under reduced motion',
      (WidgetTester tester) async {
    final AnimationController controller = AnimationController(
      vsync: const TestVSync(),
      duration: const Duration(seconds: 1),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _reducedMotionApp(
        Center(
          child: AnimatedTextSlideBoxTransition(
            controller: controller,
            text: 'Featured Projects',
            textStyle: const TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Featured Projects'), findsOneWidget);
    expect(find.byType(AnimatedSlideBox), findsNothing);
    // The shared controller is parked at its end state so no ticker runs.
    expect(controller.value, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'text reveal settles when accessible navigation asks for less motion',
      (WidgetTester tester) async {
    final AnimationController controller = AnimationController(
      vsync: const TestVSync(),
      duration: const Duration(seconds: 1),
    );
    addTearDown(controller.dispose);
    controller.forward();

    await tester.pumpWidget(
      _reducedMotionApp(
        Center(
          child: AnimatedTextSlideBoxTransition(
            controller: controller,
            text: 'Featured Projects',
            textStyle: const TextStyle(fontSize: 24),
          ),
        ),
        accessibleNavigation: true,
      ),
    );
    await tester.pump();

    expect(find.byType(AnimatedSlideBox), findsNothing);
    expect(controller.isAnimating, isFalse);
    expect(controller.value, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('menu opens without a slide under reduced motion',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
            size: Size(1200, 900), disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(body: Wrapper(page: const SizedBox.expand())),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byIcon(Icons.menu_outlined));
    // A single frame must already show the open menu; no 500ms slide.
    await tester.pump();

    expect(find.text(ksMenu.first.label), findsOneWidget);
    expect(find.byIcon(Icons.close_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
