import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/layout_adapter_ex.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';

/// Underlined text link whose weight/underline reacts to pointer hover.
///
/// The slide-box transition drives itself from [controller]; rebuilding this
/// widget on every animation tick (as an [AnimatedWidget] would) only re-ran
/// the hover style calculation, so state is used to rebuild on hover changes
/// alone.
class AnimatedHoverLink extends StatefulWidget {
  const AnimatedHoverLink({
    super.key,
    required this.label,
    required this.controller,
  });

  final AnimationController controller;
  final String label;

  @override
  State<AnimatedHoverLink> createState() => _AnimatedHoverLinkState();
}

class _AnimatedHoverLinkState extends State<AnimatedHoverLink> {
  bool _isHovered = false;

  void _onHover(bool isHovered) {
    if (isHovered == _isHovered || !mounted) return;
    setState(() => _isHovered = isHovered);
  }

  @override
  Widget build(BuildContext context) {
    final bool hover = _isHovered;
    final TextStyle style = Theme.of(context).textTheme.bodyMedium!.copyWith(
          decoration: TextDecoration.underline,
          decorationThickness: hover ? s4 : s2,
          decorationColor: hover ? kGold : kWhite50,
          color: hover ? kGold : kWhite,
          fontSize: context.adaptive<double>(s16, s18),
        );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _onHover(true),
      onExit: (_) => _onHover(false),
      child: AnimatedTextSlideBoxTransition(
        controller: widget.controller,
        coverColor: Theme.of(context).scaffoldBackgroundColor,
        text: widget.label,
        boxColor: kWhite,
        textStyle: style,
      ),
    );
  }
}
