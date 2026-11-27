import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'animated_slide_box.dart';

/// Reveals [text] with a sliding cover box, then slides the text into place.
///
/// Measurement is deferred to [didChangeDependencies] so the rendered text
/// matches the active [TextScaler]. Only inputs that affect the glyph layout
/// trigger a new [TextPainter] pass; animation ticks never do.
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
    this.visibleBoxAnimation,
    this.invisibleBoxAnimation,
    this.position,
    this.textAlign,
    this.boxColor = Colors.black,
    this.coverColor = Colors.transparent,
    this.visibleAnimationCurve = Curves.fastOutSlowIn,
    this.invisibleAnimationCurve = Curves.fastOutSlowIn,
    this.slideAnimationCurve = Curves.fastOutSlowIn,
  });

  final AnimationController controller;
  final double heightFactor;
  final double widthFactor;
  final Color boxColor;
  final Color coverColor;
  final Animation<double>? visibleBoxAnimation;
  final Animation<double>? invisibleBoxAnimation;
  final Animation<Offset>? position;
  final Curve visibleAnimationCurve;
  final Curve invisibleAnimationCurve;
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
  late AnimationController controller;
  late Animation<double> visibleAnimation;
  late Animation<double> invisibleAnimation;
  late Animation<RelativeRect> textPositionAnimation;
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

  /// Reduced motion jumps the shared controller to its final state so the
  /// reveal never starts and dependent widgets can show their end frame.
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
        oldWidget.visibleBoxAnimation != widget.visibleBoxAnimation ||
        oldWidget.invisibleBoxAnimation != widget.invisibleBoxAnimation ||
        oldWidget.visibleAnimationCurve != widget.visibleAnimationCurve ||
        oldWidget.invisibleAnimationCurve != widget.invisibleAnimationCurve;

    if (!measurementChanged && !animationChanged) return;

    controller = widget.controller;
    // Only re-run the expensive TextPainter measurement when inputs that
    // affect text layout actually changed.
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
    // Any previously-built curves are replaced below; dispose them so a
    // re-measure or controller swap never leaks listeners.
    _disposeOwnedCurves();

    // Clamp so very short labels (or heavy text scaling with a narrow box)
    // never produce a negative cover extent.
    final double visibleEnd =
        math.max(0, textWidth - (hiddenFactor * 2)).toDouble();
    final double invisibleEnd =
        math.max(0, textWidth + hiddenFactor).toDouble();

    visibleAnimation = widget.visibleBoxAnimation ??
        Tween<double>(begin: 0, end: visibleEnd).animate(
          _curve(
            controller,
            Interval(
              0,
              0.35,
              curve: widget.visibleAnimationCurve,
            ),
          ),
        );

    // The cover must end past the full text width. The visible bar is inset by
    // [hiddenFactor] on both sides, so ending the cover at `textWidth - 4`
    // left a permanent 2px strip of [boxColor] exposed at the trailing edge —
    // the stray vertical line seen next to labels like "GitHub" or
    // "Made with Flutter".
    invisibleAnimation = widget.invisibleBoxAnimation ??
        Tween<double>(begin: 0, end: invisibleEnd).animate(
          _curve(
            controller,
            Interval(
              0.35,
              0.7,
              curve: widget.invisibleAnimationCurve,
            ),
          ),
        );

    textPositionAnimation = RelativeRectTween(
      begin: RelativeRect.fromSize(
        Rect.fromLTWH(0, textHeight, textWidth, textHeight),
        Size(textWidth, textHeight),
      ),
      end: RelativeRect.fromSize(
        Rect.fromLTWH(0, 0, textWidth, textHeight),
        Size(textWidth, textHeight),
      ),
    ).animate(
      _curve(
        controller,
        Interval(0.7, 1.0, curve: widget.invisibleAnimationCurve),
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

    // Skip the cover entirely under reduced motion: the text is already at its
    // final position and a half-painted box would only add noise.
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
        clipBehavior: Clip.none,
        children: <Widget>[
          AnimatedSlideBox(
            controller: widget.controller,
            height: textHeight,
            width: textWidth,
            coverColor: widget.coverColor,
            boxColor: widget.boxColor,
            visibleBoxAnimation: visibleAnimation,
            invisibleBoxAnimation: invisibleAnimation,
          ),
          PositionedTransition(
            rect: textPositionAnimation,
            child: Text(
              widget.text,
              style: widget.textStyle,
              textAlign: widget.textAlign,
              maxLines: widget.maxLines,
            ),
          ),
        ],
      ),
    );
  }
}
