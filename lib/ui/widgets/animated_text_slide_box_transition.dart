import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'animated_slide_box.dart';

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
    extends State<AnimatedTextSlideBoxTransition>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> visibleAnimation;
  late Animation<double> invisibleAnimation;
  late Animation<RelativeRect> textPositionAnimation;
  late Size size;
  late double textWidth;
  late double textHeight;

  @override
  void initState() {
    super.initState();
    controller = widget.controller;
    setTextWidthAndHeight();
    _buildAnimations();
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
    if (measurementChanged) setTextWidthAndHeight();
    _buildAnimations();
  }

  void _buildAnimations() {
    visibleAnimation = widget.visibleBoxAnimation ??
        Tween<double>(begin: 0, end: textWidth - (hiddenFactor * 2)).animate(
          CurvedAnimation(
            parent: controller,
            curve: Interval(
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
        Tween<double>(begin: 0, end: textWidth + hiddenFactor).animate(
          CurvedAnimation(
            parent: controller,
            curve: Interval(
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
      CurvedAnimation(
        parent: controller,
        curve: Interval(0.7, 1.0, curve: widget.invisibleAnimationCurve),
      ),
    );
  }

  void setTextWidthAndHeight() {
    size = widget.text.textSize(
      style: widget.textStyle,
      maxWidth: widget.width,
      maxLines: widget.maxLines,
    );
    textWidth = size.width * widget.widthFactor;
    textHeight = size.height * widget.heightFactor;
  }

  @override
  Widget build(BuildContext context) {
    return <Widget>[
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
    ].addStack().addSizedBox(
          height: textHeight,
        );
  }
}
