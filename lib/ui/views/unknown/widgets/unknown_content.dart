import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:responsive_builder/responsive_builder.dart';

/// Responsive 404 body shared by the desktop, tablet and mobile variants.
class UnknownContent extends StatelessWidget {
  const UnknownContent({super.key});

  @override
  Widget build(BuildContext context) {
    final TextStyle titleStyle = getValueForScreenType<TextStyle>(
      context: context,
      mobile: TextStyle(
        color: kWhite,
        fontSize: 64,
        fontWeight: FontWeight.w800,
        height: 1,
        letterSpacing: 12,
      ),
      tablet: TextStyle(
        color: kWhite,
        fontSize: 72,
        fontWeight: FontWeight.w800,
        height: 1,
        letterSpacing: 16,
      ),
      desktop: TextStyle(
        color: kWhite,
        fontSize: 80,
        fontWeight: FontWeight.w800,
        height: 0.95,
        letterSpacing: 20,
      ),
    );

    final TextStyle labelStyle = getValueForScreenType<TextStyle>(
      context: context,
      mobile: TextStyle(
        color: kWhite,
        fontSize: 14,
        letterSpacing: 6,
        wordSpacing: 4,
      ),
      tablet: TextStyle(
        color: kWhite,
        fontSize: 18,
        letterSpacing: 12,
        wordSpacing: 6,
      ),
      desktop: TextStyle(
        color: kWhite,
        fontSize: 20,
        letterSpacing: 20,
        wordSpacing: 10,
      ),
    );

    return Scaffold(
      backgroundColor: kPrimary,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: s24, vertical: s32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                '404',
                textAlign: TextAlign.center,
                style: titleStyle,
              ),
              verticalSpaceSmall,
              Text(
                'PAGE NOT FOUND',
                textAlign: TextAlign.center,
                style: labelStyle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
