import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'animated_slide_box.dart';

/// Reveals [text] behind a sliding mask.
///
/// The text itself never moves: it is laid out in its final position and a
/// box sweeps over it, uncovering the heading as it leaves the slot.
class AnimatedTextSlideBoxTransition extends StatefulWidget {
  const AnimatedTextSlideBoxTransition({
    super.key,
    required this.controller,
    required this.text,
    required this.textStyle,
    this.width = double.infinity,
    this.maxLines = 1,
    this.widthFactor = 1,
    this.heightFactor = 1,
    this.position,
    this.textAlign,
    this.boxColor = Colors.black,
    this.coverColor = Colors.transparent,
    this.slideAnimationCurve = Curves.fastOutSlowIn,
  });

  final AnimationController controller;
  final double heightFactor;
  final double widthFactor;
  final Color boxColor;
  final Color coverColor;
  final Animation<Offset>? position;
  final Curve slideAnimationCurve;
  final String text;
  final TextStyle? textStyle;
  final TextAlign? textAlign;
  final double width;
  final int maxLines;

  @override
  State<AnimatedTextSlideBoxTransition> createState() =>
      _AnimatedTextSlideBoxTransitionState();
}

class _AnimatedTextSlideBoxTransitionState
    extends State<AnimatedTextSlideBoxTransition> {
  /// Width of the accent edge that leads the mask across the text.
  static const double _accentWidth = hiddenFactor * 3;

  late AnimationController controller;
  late Animation<Offset> maskSlideAnimation;
  TextScaler _textScaler = TextScaler.noScaling;
  bool _hasMeasured = false;
  final List<CurvedAnimation> _curves = <CurvedAnimation>[];
  double textWidth = 0;
  double textHeight = 0;

  @override
  void initState() {
    super.initState();
    controller = widget.controller;
    _buildAnimations();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final TextScaler scaler = MediaQuery.textScalerOf(context);
    if (!_hasMeasured || scaler != _textScaler) {
      _hasMeasured = true;
      _textScaler = scaler;
      _measureText();
      _buildAnimations();
    }

    _settleForReducedMotion();
  }

  // Reduced motion jumps straight to the finished state.
  void _settleForReducedMotion() {
    if (!context.reduceMotion || controller.value >= 1) return;
    if (controller.isAnimating) controller.stop();
    controller.value = 1;
  }

  @override
  void didUpdateWidget(covariant AnimatedTextSlideBoxTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool measurementChanged = oldWidget.text != widget.text ||
        oldWidget.textStyle != widget.textStyle ||
        oldWidget.width != widget.width ||
        oldWidget.widthFactor != widget.widthFactor ||
        oldWidget.heightFactor != widget.heightFactor ||
        oldWidget.maxLines != widget.maxLines;
    final bool animationChanged = oldWidget.controller != widget.controller ||
        oldWidget.slideAnimationCurve != widget.slideAnimationCurve;

    if (!measurementChanged && !animationChanged) return;

    controller = widget.controller;
    // Only re-measure when something that affects glyph layout changed.
    if (measurementChanged) _measureText();
    _buildAnimations();
    _settleForReducedMotion();
  }

  @override
  void dispose() {
    _disposeOwnedCurves();
    super.dispose();
  }

  CurvedAnimation _curve(Animation<double> parent, Curve curve) {
    final CurvedAnimation animation =
        CurvedAnimation(parent: parent, curve: curve);
    _curves.add(animation);
    return animation;
  }

  void _disposeOwnedCurves() {
    for (final CurvedAnimation curve in _curves) {
      curve.dispose();
    }
    _curves.clear();
  }

  void _buildAnimations() {
    // Dispose replaced curves so re-measuring cannot leak listeners.
    _disposeOwnedCurves();

    // The mask starts covering the whole slot and slides one text-width to the
    // right, so it uncovers the heading left to right and ends off the slot.
    maskSlideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(1, 0),
    ).animate(
      _curve(
        controller,
        Interval(0.15, 0.9, curve: widget.slideAnimationCurve),
      ),
    );
  }

  void _measureText() {
    final Size size = widget.text.textSize(
      style: widget.textStyle,
      maxWidth: widget.width,
      maxLines: widget.maxLines,
      textScaler: _textScaler,
    );
    textWidth = size.width * widget.widthFactor;
    textHeight = size.height * widget.heightFactor;
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = context.reduceMotion;

    // No mask under reduced motion; the text is already in place.
    if (reduceMotion) {
      return SizedBox(
        height: textHeight,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          child: Text(
            widget.text,
            style: widget.textStyle,
            textAlign: widget.textAlign,
            maxLines: widget.maxLines,
          ),
        ),
      );
    }

    return SizedBox(
      height: textHeight,
      child: Stack(
        children: <Widget>[
          // Static heading: it is laid out in its final position and stays
          // there, only the mask above it moves.
          SizedBox(
            width: textWidth,
            height: textHeight,
            child: Text(
              widget.text,
              style: widget.textStyle,
              textAlign: widget.textAlign,
              maxLines: widget.maxLines,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            width: textWidth,
            height: textHeight,
            // The mask slides out at paint time, which the stack cannot see,
            // so clip it here or its accent edge lingers beside the heading.
            child: ClipRect(
              child: SlideTransition(
                position: maskSlideAnimation,
                child: Container(
                  decoration: BoxDecoration(
                    color: widget.coverColor,
                    border: Border(
                      left: BorderSide(
                        color: widget.boxColor,
                        width: math.min(_accentWidth, textWidth),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
