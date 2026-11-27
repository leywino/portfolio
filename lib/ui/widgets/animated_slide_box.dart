import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// credit to [https://davidcobbina.com] for his amazing artwork 👏🏻👏🏻
const double hiddenFactor = 2.0;

/// The two-way covering box used by the text reveal.
///
/// Values are derived from the controller during [build]; the previous
/// implementation built a `Tween` plus two `CurvedAnimation`s in the widget
/// constructor, so every parent rebuild allocated listeners that were never
/// disposed.
class AnimatedSlideBox extends AnimatedWidget {
  AnimatedSlideBox({
    super.key,
    required this.controller,
    required this.height,
    required this.width,
    this.visibleBoxAnimation,
    this.invisibleBoxAnimation,
    this.boxColor = Colors.black,
    this.coverColor = Colors.transparent,
    this.isVertical = false,
    this.visibleBoxCurve = Curves.fastOutSlowIn,
    this.invisibleBoxCurve = Curves.fastOutSlowIn,
  })  : _visibleInterval = Interval(0, 0.5, curve: visibleBoxCurve),
        _invisibleInterval = Interval(0.5, 1.0, curve: invisibleBoxCurve),
        super(listenable: controller);

  final bool isVertical;
  final AnimationController controller;
  final double height;
  final double width;
  final Color boxColor;
  final Color coverColor;
  final Curve visibleBoxCurve;
  final Curve invisibleBoxCurve;
  final Animation<double>? visibleBoxAnimation;
  final Animation<double>? invisibleBoxAnimation;
  final Interval _visibleInterval;
  final Interval _invisibleInterval;

  /// Extent of the visible bar. Clamped so a box narrower than
  /// [hiddenFactor] * 2 can never go negative.
  double get _visibleMax =>
      isVertical ? height : math.max(0, width - (hiddenFactor * 2)).toDouble();

  double get _invisibleMax => isVertical ? height : width;

  double get _verticalExtent =>
      math.max(0, height - (hiddenFactor * 2)).toDouble();

  @override
  Widget build(BuildContext context) {
    final double progress = controller.value;
    final Animation<double>? visibleAnimation = visibleBoxAnimation;
    final Animation<double>? invisibleAnimation = invisibleBoxAnimation;

    final double visibleValue = visibleAnimation?.value ??
        _visibleMax * _visibleInterval.transform(progress);
    final double invisibleValue = invisibleAnimation?.value ??
        _invisibleMax * _invisibleInterval.transform(progress);

    // This build runs on every animation tick, so it returns the widget tree
    // directly instead of allocating intermediate extension lists.
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            top: hiddenFactor,
            left: hiddenFactor,
            child: SizedBox(
              width: isVertical ? _visibleMax : visibleValue,
              height: isVertical ? visibleValue : _verticalExtent,
              child: ColoredBox(color: boxColor),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: SizedBox(
              width: isVertical ? width : invisibleValue,
              height: isVertical ? invisibleValue : height,
              child: ColoredBox(color: coverColor),
            ),
          ),
        ],
      ),
    );
  }
}
