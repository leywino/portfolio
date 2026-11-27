import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/animated_hover_link.dart';
import 'package:visibility_detector/visibility_detector.dart';

class IntroSocials extends StatelessWidget {
  const IntroSocials({
    super.key,
    required AnimationController animationController,
  }) : _animationController = animationController;

  final AnimationController _animationController;

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: const ValueKey("intro_socials"),
      onVisibilityChanged: (info) {
        if (!context.mounted) return;
        // The intro controller is started by IntroSection. Only nudge it
        // forward if it somehow has not started; never reset it, otherwise the
        // typed name would be wiped out when scrolling past the hero.
        if (info.visibleFraction > 0.3 &&
            !_animationController.isAnimating &&
            !_animationController.isCompleted) {
          _animationController.forward();
        }
      },
      child: <Widget>[
        AnimatedHoverLink(
          label: ksGithub,
          controller: _animationController,
        ).addInkWell(
          onTap: ksGithubLink.launchWebsite,
        ),
        SizedBox(
          width: s24,
          child: Text(
            ksSlash,
            textAlign: TextAlign.center,
            style: TextStyle(color: kInkSubtle),
          ),
        ),
        AnimatedHoverLink(
          label: ksLinkedIn,
          controller: _animationController,
        ).addInkWell(
          onTap: ksLinkedInLink.launchWebsite,
        ),
      ].addWrap(
        spacing: s8,
        vSpacing: s4,
        crossAxisAlignment: WrapCrossAlignment.center,
      ),
    );
  }
}
