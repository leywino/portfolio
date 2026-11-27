import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

/// One vertical sector of the route-change wipe.
///
/// The curve intervals are folded once in the constructor and evaluated in
/// [build]; the previous implementation built a `Tween` + two
/// `CurvedAnimation`s for all ten sectors on every [Wrapper] rebuild and never
/// disposed them.
class CustomPageTransition extends AnimatedWidget {
  CustomPageTransition({
    super.key,
    required this.startController,
    this.index = 0,
    required this.height,
    required this.width,
    this.boxColor = kBlack,
    this.coverColor = const Color(0xFFD8D8D8),
    required this.slideInterval,
    this.visibleBoxCurve = Curves.easeInOut,
    this.invisibleBoxCurve = Curves.easeInOut,
  })  : _visibleInterval = Interval(
          slideInterval.begin,
          slideInterval.end,
          curve: visibleBoxCurve,
        ),
        _invisibleInterval = Interval(
          slideInterval.end,
          1,
          curve: invisibleBoxCurve,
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
  final Interval _visibleInterval;
  final Interval _invisibleInterval;

  @override
  Widget build(BuildContext context) {
    final double value = startController.value;
    final double visibleHeight = height * _visibleInterval.transform(value);
    final double invisibleHeight = height * _invisibleInterval.transform(value);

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
              height: visibleHeight,
              child: ColoredBox(color: boxColor),
            ),
          ),
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              height: invisibleHeight,
              child: ColoredBox(color: coverColor),
            ),
          ),
        ],
      ),
    );
  }
}
