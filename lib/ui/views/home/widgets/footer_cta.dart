import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:personal_portfolio/extensions/widget_ex.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

class FooterCTA extends StatelessWidget {
  const FooterCTA(
      {super.key,
      required DeviceScreenType deviceType,
      required this.textController})
      : _deviceType = deviceType;

  final DeviceScreenType _deviceType;
  final AnimationController textController;

  @override
  Widget build(BuildContext context) {
    final isMobile = _deviceType == DeviceScreenType.mobile;
    final theme = Theme.of(context).textTheme;

    return <Widget>[
      AnimatedTextSlideBoxTransition(
        boxColor: kGold,
        coverColor: kSurfaceElevated,
        controller: textController,
        text: ksWorkingTogether,
        textStyle: theme.titleMedium!.copyWith(
          color: kInk,
          fontWeight: FontWeight.w700,
          fontFamily: "JetBrainsMono",
          fontSize: isMobile ? 24 : 30,
          height: 1.25,
          letterSpacing: -0.4,
        ),
        textAlign: isMobile ? TextAlign.center : TextAlign.left,
        maxLines: isMobile ? 2 : 1,
        width: isMobile ? screenWidth(context) - s32 : double.infinity,
      ),
      verticalSpaceTiny,
      AnimatedTextSlideBoxTransition(
        boxColor: kSage,
        coverColor: kSurfaceElevated,
        controller: textController,
        text: ksOpenToWork.toUpperCase(),
        textStyle: theme.bodySmall!.copyWith(
          color: kSage,
          fontFamily: "JetBrainsMono",
          letterSpacing: 1.8,
          fontWeight: FontWeight.w700,
        ),
        textAlign: isMobile ? TextAlign.center : TextAlign.left,
      ),
    ]
        .addColumn(
          crossAxisAlignment:
              isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
        )
        .addContainer(
          padding: EdgeInsets.only(left: isMobile ? s0 : s16, bottom: s24),
        );
  }
}
