import 'package:material_ui/material_ui.dart';

import 'package:responsive_builder/responsive_builder.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

class IntroJob extends StatelessWidget {
  const IntroJob({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      "$ksIamA $ksFlutterDev",
      style: getValueForScreenType<TextStyle>(
          context: context,
          desktop: Theme.of(context).textTheme.displayMedium!,
          mobile:
              Theme.of(context).textTheme.displaySmall!.copyWith(fontSize: 22),
          tablet: Theme.of(context)
              .textTheme
              .displaySmall!
              .copyWith(fontSize: screenWidth(context) * 0.044)),
      textAlign: TextAlign.start,
    );
  }
}
