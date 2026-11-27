import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:personal_portfolio/ui/widgets/typewriter_text.dart';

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
      desktop: textTheme.displayLarge!,
      tablet: textTheme.displayMedium!,
      mobile: textTheme.displaySmall!.copyWith(fontSize: s38),
    ).copyWith(
      fontWeight: FontWeight.w700,
      color: kInk,
      letterSpacing: -1.4,
      height: 1.02,
    );

    return Semantics(
      header: true,
      child: RepaintBoundary(
        child: TypewriterText(
          text: ksRealName,
          controller: animationController,
          style: nameStyle,
          cursorColor: kGold,
          cursorWidth: 3,
          maxLines: 2,
        ),
      ),
    );
  }
}
