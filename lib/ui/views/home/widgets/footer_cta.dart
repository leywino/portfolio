import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';

class FooterCTA extends StatelessWidget {
  const FooterCTA({
    super.key,
    required DeviceScreenType deviceType,
    required this.textController,
  }) : _deviceType = deviceType;

  final DeviceScreenType _deviceType;
  final AnimationController textController;

  @override
  Widget build(BuildContext context) {
    final bool isMobile = _deviceType == DeviceScreenType.mobile;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedTextSlideBoxTransition(
              boxColor: kGold,
              coverColor: kSurface,
              controller: textController,
              text: ksWorkingTogether,
              textStyle: textTheme.titleLarge!.copyWith(
                color: kInk,
                fontSize: isMobile ? 24 : 30,
                height: 1.25,
                letterSpacing: -0.4,
              ),
              maxLines: 3,
              width: constraints.maxWidth,
            ),
            const SizedBox(height: s12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: s6,
                  height: s6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: kSage,
                  ),
                ),
                const SizedBox(width: s8),
                Flexible(
                  child: Text(
                    ksOpenToWork.toUpperCase(),
                    style: textTheme.bodySmall!.copyWith(
                      color: kSage,
                      letterSpacing: 1.8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
