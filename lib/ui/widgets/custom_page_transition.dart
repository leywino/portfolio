import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

class CustomPageTransition extends AnimatedWidget {
  CustomPageTransition({
    super.key,
    required this.startController,
    this.index = 0,
    required this.height,
    required this.width,
    this.visibleBoxAnimation,
    this.invisibleBoxAnimation,
    this.boxColor = kBlack,
    this.coverColor = const Color(0xFFD8D8D8),
    required this.slideInterval,
    this.visibleBoxCurve = Curves.easeInOut,
    this.invisibleBoxCurve = Curves.easeInOut,
  })  : visibleAnimation = visibleBoxAnimation ??
            Tween<double>(begin: 0, end: height).animate(
              CurvedAnimation(
                parent: startController,
                curve: Interval(
                  slideInterval.begin,
                  slideInterval.end,
                  curve: visibleBoxCurve,
                ),
              ),
            ),
        invisibleAnimation = invisibleBoxAnimation ??
            Tween<double>(begin: 0, end: height).animate(
              CurvedAnimation(
                parent: startController,
                curve: Interval(
                  slideInterval.end,
                  1,
                  curve: invisibleBoxCurve,
                ),
              ),
            ),
        super(listenable: startController);

  final AnimationController startController;
  final double height;
  final int index;
  final double width;
  final Color boxColor;
  final Color coverColor;
  final Curve visibleBoxCurve;
  final Curve invisibleBoxCurve;
  final Interval slideInterval;
  final Animation<double>? visibleBoxAnimation;
  final Animation<double>? invisibleBoxAnimation;

  /// Precomputed once so animation ticks don't allocate new tweens/curves.
  final Animation<double> visibleAnimation;
  final Animation<double> invisibleAnimation;

  @override
  Widget build(BuildContext context) {
    // Plain [ColoredBox] + [SizedBox] instead of a decorated [Container]: this
    // build runs for every sector on every animation tick, so it avoids
    // allocating a BoxDecoration per frame.
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              height: visibleAnimation.value,
              child: ColoredBox(color: boxColor),
            ),
          ),
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              height: invisibleAnimation.value,
              child: ColoredBox(color: coverColor),
            ),
          ),
        ],
      ),
    );
  }
}
