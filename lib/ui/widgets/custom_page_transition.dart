import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

/// One vertical sector of the route-change wipe.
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

    // Plain boxes instead of decorated containers: this builds every tick.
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
