import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';
import 'package:responsive_builder/responsive_builder.dart';

class IntroName extends StatelessWidget {
  const IntroName({
    super.key,
    required this.animationController,
  });

  final AnimationController animationController;

  @override
  Widget build(BuildContext context) {
    final children = [
      Text(
        ksHiMyNameIs,
        style: getValueForScreenType<TextStyle>(
            context: context,
            desktop: Theme.of(context).textTheme.displayMedium!,
            mobile: Theme.of(context).textTheme.displaySmall!,
            tablet: Theme.of(context)
                .textTheme
                .displaySmall!
                .copyWith(fontSize: screenWidth(context) * 0.044)),
      ),
      horizontalSpaceMassive,
      AnimatedTextSlideBoxTransition(
        text: ksRealName,
        controller: animationController,
        boxColor: kWhite,
        coverColor: Theme.of(context).scaffoldBackgroundColor,
        textStyle: getValueForScreenType<TextStyle>(
            context: context,
            desktop: Theme.of(context)
                .textTheme
                .displayMedium!
                .copyWith(fontWeight: FontWeight.bold, color: kCoralPink),
            mobile: Theme.of(context)
                .textTheme
                .displaySmall!
                .copyWith(fontWeight: FontWeight.bold, color: kCoralPink),
            tablet: Theme.of(context).textTheme.displaySmall!.copyWith(
                  fontWeight: FontWeight.bold,
                  color: kCoralPink,
                  fontSize: screenWidth(context) * 0.044,
                )),
      ),
    ];

    return ScreenTypeLayout.builder(
      // Wrap (instead of Row) so long names / large text scaling can never
      // overflow horizontally on tablet and desktop widths.
      desktop: (context) => Wrap(
        alignment: WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      ),
      tablet: (context) => Wrap(
        alignment: WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      ),
      mobile: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
