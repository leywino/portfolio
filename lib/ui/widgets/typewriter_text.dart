import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/context_ex.dart';

/// Reveals [text] character by character as [controller] advances and renders a
/// decorative trailing caret.
///
/// The caret is purely visual: it is excluded from semantics and text
/// selection, ignores pointers, and fades out as soon as the full text has been
/// typed. No timers are used, and every owned animation is disposed with the
/// widget. When the platform asks for reduced motion the full text is shown
/// immediately without a caret.
class TypewriterText extends StatefulWidget {
  const TypewriterText({
    super.key,
    required this.controller,
    required this.text,
    this.style,
    this.textAlign,
    this.maxLines,
    this.cursorColor,
    this.cursorWidth = 2,
    this.blinkDuration = const Duration(milliseconds: 530),
    this.cursorFadeDuration = const Duration(milliseconds: 220),
    this.typingFraction = 0.6,
  }) : assert(
          typingFraction > 0 && typingFraction <= 1,
          'typingFraction must be within (0, 1].',
        );

  final AnimationController controller;
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final Color? cursorColor;
  final double cursorWidth;
  final Duration blinkDuration;
  final Duration cursorFadeDuration;

  /// The fraction of [controller] spent typing. The remaining time holds the
  /// fully typed text, which keeps the reveal in step with the rest of the hero
  /// animation.
  final double typingFraction;

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText>
    with SingleTickerProviderStateMixin {
  late AnimationController _blinkController;
  late CurvedAnimation _blinkCurve;
  late Animation<double> _blinkAnimation;
  bool _cursorVisible = false;
  bool _reduceMotion = false;
  Color? _caretColor;
  double _caretHeight = 28;

  @override
  void initState() {
    super.initState();
    _blinkController = AnimationController(
      vsync: this,
      duration: widget.blinkDuration,
      value: 1,
    );
    _blinkCurve = CurvedAnimation(
      parent: _blinkController,
      curve: Curves.easeInOut,
    );
    _blinkAnimation = Tween<double>(begin: 1, end: 0).animate(_blinkCurve);
    widget.controller.addStatusListener(_handleStatus);
    widget.controller.addListener(_handleTick);
    _cursorVisible = _shouldAnimateCursor;
    if (_cursorVisible) _startBlinking();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTextMetrics();

    final bool reduceMotion = context.reduceMotion;
    if (reduceMotion == _reduceMotion) return;
    _reduceMotion = reduceMotion;
    if (_reduceMotion) {
      _blinkController.stop();
      _cursorVisible = false;
    } else {
      _syncCursor();
    }
  }

  @override
  void didUpdateWidget(covariant TypewriterText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.style != widget.style ||
        oldWidget.cursorColor != widget.cursorColor) {
      _syncTextMetrics();
    }
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeStatusListener(_handleStatus);
      oldWidget.controller.removeListener(_handleTick);
      widget.controller.addStatusListener(_handleStatus);
      widget.controller.addListener(_handleTick);
      _syncCursor();
    }
  }

  /// Resolves the caret colour and height once per dependency change instead
  /// of once per animation tick.
  void _syncTextMetrics() {
    final TextStyle style = widget.style ?? const TextStyle();
    final double fontSize =
        MediaQuery.textScalerOf(context).scale(style.fontSize ?? 24);
    _caretHeight = fontSize * 1.12;
    _caretColor = widget.cursorColor ??
        style.color ??
        Theme.of(context).colorScheme.primary;
  }

  bool get _shouldAnimateCursor =>
      !_reduceMotion &&
      (widget.controller.isAnimating || widget.controller.value > 0) &&
      widget.controller.value < widget.typingFraction;

  void _handleTick() {
    if (!_cursorVisible || _reduceMotion) return;
    if (widget.controller.value >= widget.typingFraction) {
      _hideCursor();
    }
  }

  void _handleStatus(AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.forward ||
        status == AnimationStatus.reverse) {
      _showCursor();
    } else {
      _hideCursor();
    }
  }

  void _syncCursor() {
    if (!mounted) return;
    if (_shouldAnimateCursor) {
      _showCursor();
    } else {
      _hideCursor();
    }
  }

  void _showCursor() {
    if (_reduceMotion) return;
    if (!_cursorVisible) {
      setState(() => _cursorVisible = true);
    }
    _startBlinking();
  }

  void _startBlinking() {
    if (_reduceMotion || !_shouldAnimateCursor) return;
    if (_blinkController.isAnimating) return;
    _blinkController.repeat(reverse: true);
  }

  void _hideCursor() {
    _blinkController.stop();
    _blinkController.value = 1;
    if (!_cursorVisible) return;
    setState(() => _cursorVisible = false);
  }

  @override
  void dispose() {
    widget.controller.removeStatusListener(_handleStatus);
    widget.controller.removeListener(_handleTick);
    _blinkCurve.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion) {
      return Text(
        widget.text,
        style: widget.style,
        textAlign: widget.textAlign,
        maxLines: widget.maxLines,
      );
    }

    // The hidden full-text copy only reserves the final footprint; it never
    // changes while typing, so it is supplied as the builder's cached child.
    final Widget footprint = ExcludeSemantics(
      child: Opacity(
        opacity: 0,
        child: Text(
          widget.text,
          style: widget.style,
          textAlign: widget.textAlign,
          maxLines: widget.maxLines,
        ),
      ),
    );

    return Semantics(
      label: widget.text,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: widget.controller,
          child: footprint,
          builder: (BuildContext context, Widget? child) {
            final double progress =
                (widget.controller.value / widget.typingFraction)
                    .clamp(0.0, 1.0);
            final int typedLength = (widget.text.length * progress).round();
            final String typedText = widget.text.substring(0, typedLength);

            return Stack(
              children: <Widget>[
                child!,
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Text.rich(
                    TextSpan(
                      children: <InlineSpan>[
                        TextSpan(text: typedText, style: widget.style),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: _Caret(
                            visible: _cursorVisible,
                            height: _caretHeight,
                            width: widget.cursorWidth,
                            color: _caretColor ??
                                Theme.of(context).colorScheme.primary,
                            fadeDuration: widget.cursorFadeDuration,
                            blink: _blinkAnimation,
                          ),
                        ),
                      ],
                    ),
                    textAlign: widget.textAlign,
                    maxLines: widget.maxLines,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Decorative caret: never selectable, never announced, never hit-testable.
class _Caret extends StatelessWidget {
  const _Caret({
    required this.visible,
    required this.height,
    required this.width,
    required this.color,
    required this.fadeDuration,
    required this.blink,
  });

  final bool visible;
  final double height;
  final double width;
  final Color color;
  final Duration fadeDuration;
  final Animation<double> blink;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: SelectionContainer.disabled(
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: fadeDuration,
            curve: Curves.easeOutCubic,
            child: FadeTransition(
              opacity: blink,
              child: RepaintBoundary(
                child: Container(
                  width: width,
                  height: height,
                  margin: const EdgeInsets.only(left: 4),
                  color: color,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
