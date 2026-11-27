import 'package:material_ui/material_ui.dart';

/// Slides [child] from [beginOffset] to [targetOffset] with [controller].
///
/// The curve is built once per controller/curve pair instead of on every
/// build, so rebuilds no longer allocate a listener that is never released.
class AnimatedSlideTransition extends StatefulWidget {
  const AnimatedSlideTransition({
    super.key,
    required this.controller,
    required this.child,
    this.position,
    this.beginOffset = const Offset(0, 1),
    this.targetOffset = const Offset(0, 0),
    this.curve = Curves.ease,
    this.hasHoverTransition = false,
  });

  final AnimationController controller;
  final Animation<Offset>? position;
  final Offset beginOffset;
  final Offset targetOffset;
  final Curve curve;
  final bool hasHoverTransition;
  final Widget child;

  @override
  State<AnimatedSlideTransition> createState() =>
      _AnimatedSlideTransitionState();
}

class _AnimatedSlideTransitionState extends State<AnimatedSlideTransition> {
  Animation<Offset>? _position;
  CurvedAnimation? _curve;

  @override
  void initState() {
    super.initState();
    _buildAnimation();
  }

  @override
  void didUpdateWidget(covariant AnimatedSlideTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller &&
        oldWidget.position == widget.position &&
        oldWidget.beginOffset == widget.beginOffset &&
        oldWidget.targetOffset == widget.targetOffset &&
        oldWidget.curve == widget.curve) {
      return;
    }
    _buildAnimation();
  }

  void _buildAnimation() {
    _disposeCurve();
    final Animation<Offset>? provided = widget.position;
    if (provided != null) {
      _position = provided;
      return;
    }
    final CurvedAnimation curve =
        CurvedAnimation(parent: widget.controller, curve: widget.curve);
    _curve = curve;
    _position = Tween<Offset>(
      begin: widget.beginOffset,
      end: widget.targetOffset,
    ).animate(curve);
  }

  void _disposeCurve() {
    _curve?.dispose();
    _curve = null;
  }

  @override
  void dispose() {
    _disposeCurve();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _position!,
      child: widget.child,
    );
  }
}
