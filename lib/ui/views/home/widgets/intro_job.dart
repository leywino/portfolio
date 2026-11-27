import 'package:material_ui/material_ui.dart';

import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';

class IntroJob extends StatelessWidget {
  const IntroJob({super.key});

  @override
  Widget build(BuildContext context) {
    final TextStyle baseStyle = getValueForScreenType<TextStyle>(
      context: context,
      desktop: Theme.of(context).textTheme.headlineSmall!,
      tablet: Theme.of(context).textTheme.titleLarge!,
      mobile: Theme.of(context).textTheme.titleMedium!,
    );

    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          TextSpan(
            text: '$ksIamA ',
            style: baseStyle.copyWith(
              color: kInkMuted,
              fontWeight: FontWeight.w400,
            ),
          ),
          TextSpan(
            text: ksFlutterDev,
            style: baseStyle.copyWith(
              color: kInk,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      style: baseStyle,
      textAlign: TextAlign.start,
    );
  }
}
