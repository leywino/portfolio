import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/typewriter_text.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';

class IntroName extends StatelessWidget {
  const IntroName({
    super.key,
    required this.animationController,
  });

  final AnimationController animationController;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final TextStyle nameStyle = getValueForScreenType<TextStyle>(
      context: context,
      desktop: textTheme.displayMedium!
          .copyWith(fontWeight: FontWeight.bold, color: kCoralPink),
      mobile: textTheme.displaySmall!
          .copyWith(fontWeight: FontWeight.bold, color: kCoralPink),
      tablet: textTheme.displaySmall!.copyWith(
        fontWeight: FontWeight.bold,
        color: kCoralPink,
        fontSize: screenWidth(context) * 0.044,
      ),
    );

    final children = [
      Text(
        ksHiMyNameIs,
        style: getValueForScreenType<TextStyle>(
          context: context,
          desktop: textTheme.titleSmall!,
          mobile: textTheme.bodyLarge!,
          tablet: textTheme.bodyLarge!,
        ).copyWith(
          color: kInkMuted,
          fontWeight: FontWeight.w500,
          letterSpacing: 2.4,
          height: 1.4,
        ),
      ),
      horizontalSpaceMassive,
      RepaintBoundary(
        child: TypewriterText(
          text: ksRealName,
          controller: animationController,
          style: nameStyle,
          cursorColor: kCoralPink,
          cursorWidth: 3,
          maxLines: 2,
        ),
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
