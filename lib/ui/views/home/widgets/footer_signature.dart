import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';

class FooterSignature extends StatelessWidget {
  const FooterSignature({
    super.key,
    required this.scrollToUp,
    required this.textController,
  });

  final Function()? scrollToUp;
  final AnimationController textController;

  @override
  Widget build(BuildContext context) {
    return <Widget>[
      IconButton(
        onPressed: scrollToUp,
        tooltip: ksBackToTop,
        icon: Icon(
          Icons.keyboard_arrow_up,
          color: kInkMuted,
        ),
        hoverColor: kGold.withValues(alpha: 0.12),
        iconSize: s20,
      ),
      <Widget>[
        <Widget>[
          AnimatedTextSlideBoxTransition(
            controller: textController,
            text: ksMadeWith,
            textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: kInkMuted,
                  fontSize: context.adaptive(10, 12, 10),
                ),
            boxColor: kInkMuted,
            coverColor: kSurfaceElevated,
          ),
          horizontalSpaceSmall,
          Icon(
            Icons.favorite_rounded,
            color: kCoral,
            size: context.adaptive(12, 20, 16),
          )
        ].addRow(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min),
        verticalSpaceTiny,
        Text(ksCC,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: kInkSubtle,
                  fontSize: context.adaptive(9, 12, 9),
                )),
        verticalSpaceMedium
      ].addColumn(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center),
    ].addColumn(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceBetween);
  }
}
