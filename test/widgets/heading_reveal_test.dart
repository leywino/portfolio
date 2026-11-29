import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';

/// The heading must be static: it is laid out once, and a mask box slides
/// across the slot to uncover it. Nothing may move, fade or scale the text.
void main() {
  testWidgets('heading reveal uncovers static text with a sliding mask',
      (WidgetTester tester) async {
    final AnimationController controller = AnimationController(
      vsync: const TestVSync(),
      duration: const Duration(seconds: 1),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const SizedBox(height: 10),
                AnimatedTextSlideBoxTransition(
                  controller: controller,
                  text: 'Experience',
                  textStyle: const TextStyle(
                    fontSize: 40,
                    height: 1.2,
                    color: Color(0xFFFFFFFF),
                  ),
                  boxColor: const Color(0xFFE0A030),
                  coverColor: const Color(0xFF101010),
                ),
                const SizedBox(height: 200),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final Finder reveal = find.byType(AnimatedTextSlideBoxTransition);
    final Finder mask = find.descendant(
      of: reveal,
      matching: find.byType(SlideTransition),
    );

    // Nothing animates the text itself.
    expect(
      find.descendant(of: reveal, matching: find.byType(FadeTransition)),
      findsNothing,
    );
    expect(
      find.descendant(of: reveal, matching: find.byType(PositionedTransition)),
      findsNothing,
    );

    final Rect slot = tester.getRect(reveal);
    final Rect text = tester.getRect(find.text('Experience'));

    // The text sits in its slot from the first frame.
    expect(text.top, slot.top);
    expect(text.left, slot.left);

    // The mask covers the whole slot before the reveal starts.
    expect(tester.getRect(mask), slot);
    expect(
      tester.widget<SlideTransition>(mask).position.value,
      Offset.zero,
    );

    controller.value = 1;
    await tester.pump();

    // The text has not moved a pixel.
    expect(tester.getRect(find.text('Experience')), text);

    // The mask has travelled one text-width right, clearing the slot.
    expect(
      tester.widget<SlideTransition>(mask).position.value,
      const Offset(1, 0),
    );
  });
}
