import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/context_ex.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Fades and lifts [child] the first time it scrolls into view.
///
/// The reveal is one-shot: scrolling back up never replays it, and content
/// that is already on screen at first paint is shown as-is instead of fading
/// in. Under reduced motion the child is always fully visible.
class RevealOnScroll extends StatefulWidget {
  const RevealOnScroll({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.rise = s24,
    this.duration = durationReveal,
    this.curve = kStandardCurve,
  });

  final Widget child;

  /// Waits before starting, so siblings can stagger.
  final Duration delay;

  /// How far the child travels up into place, in pixels.
  final double rise;

  final Duration duration;
  final Curve curve;

  @override
  State<RevealOnScroll> createState() => _RevealOnScrollState();
}

class _RevealOnScrollState extends State<RevealOnScroll>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _entrance;
  Timer? _delayTimer;

  /// First visibility verdict has been taken.
  bool _decided = false;

  /// The child is revealed (or was visible from the start).
  bool _revealed = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    // Starts settled so nothing is ever left invisible if the detector never
    // reports; off-screen children are re-armed by the first verdict below.
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: 1,
    );
    _entrance = CurvedAnimation(parent: _controller, curve: widget.curve);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduceMotion = context.reduceMotion;
    if (reduceMotion == _reduceMotion) return;
    _reduceMotion = reduceMotion;
    if (!_reduceMotion) return;
    _delayTimer?.cancel();
    _decided = true;
    _revealed = true;
    _controller.value = 1;
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _entrance.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleVisibility(VisibilityInfo info) {
    if (_reduceMotion || _revealed) return;
    final bool visible = info.visibleFraction > 0;
    if (!_decided) {
      _decided = true;
      // Already on screen at first paint: keep it, no entrance animation.
      if (visible) {
        _revealed = true;
        return;
      }
      // Off screen: arm the reveal for when it scrolls in.
      _controller.value = 0;
      return;
    }
    if (!visible) return;
    _revealed = true;
    _start();
  }

  void _start() {
    if (widget.delay == Duration.zero) {
      _controller.forward();
      return;
    }
    _delayTimer = Timer(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      // Unique per state object and stable across rebuilds.
      key: ObjectKey(this),
      onVisibilityChanged: _handleVisibility,
      child: AnimatedBuilder(
        animation: _entrance,
        child: widget.child,
        builder: (BuildContext context, Widget? child) {
          final double t = _entrance.value;
          if (t >= 1) return child!;
          return Transform.translate(
            offset: Offset(0, widget.rise * (1 - t)),
            child: Opacity(opacity: t, child: child),
          );
        },
      ),
    );
  }
}
