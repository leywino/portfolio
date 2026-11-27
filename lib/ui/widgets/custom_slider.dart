import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constant_colors.dart';

/// A single footer "wipe" bar driven by the shared footer controller.
///
/// Values are derived from [animation] during build instead of pre-building
/// tweens and [CurvedAnimation]s, which allocated a new animation graph on
/// every footer rebuild and could never be disposed.
class CustomSlider extends AnimatedWidget {
  const CustomSlider({
    super.key,
    required this.width,
    required this.height,
    this.color = kBlack,
    this.isForward = true,
    required this.interval,
    required this.animation,
  }) : super(listenable: animation);

  final Animation<double> animation;
  final double width;
  final double height;
  final Color color;
  final bool isForward;
  final Interval interval;

  @override
  Widget build(BuildContext context) {
    final double eased = Curves.easeInOut.transform(animation.value);
    final double progress = isForward ? interval.transform(eased) : 1 - eased;

    return SizedBox(
      width: width * progress.clamp(0.0, 1.0),
      height: height,
      child: ColoredBox(color: color),
    );
  }
}
