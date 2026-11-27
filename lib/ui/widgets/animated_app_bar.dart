import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

/// Slides the app bar away while the route wipe covers the screen.
class AnimatedAppBar extends PreferredSize {
  const AnimatedAppBar({
    super.key,
    required this.appBar,
    required this.animation,
  }) : super(
          child: appBar,
          preferredSize: const Size.fromHeight(s100),
        );

  final Widget appBar;

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return _SlideAwayBar(animation: animation, child: appBar);
  }
}

class _SlideAwayBar extends StatefulWidget {
  const _SlideAwayBar({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  State<_SlideAwayBar> createState() => _SlideAwayBarState();
}

class _SlideAwayBarState extends State<_SlideAwayBar> {
  late CurvedAnimation _curve;
  late Animation<Offset> _position;

  @override
  void initState() {
    super.initState();
    _buildAnimation();
  }

  @override
  void didUpdateWidget(covariant _SlideAwayBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation == widget.animation) return;
    _curve.dispose();
    _buildAnimation();
  }

  void _buildAnimation() {
    _curve =
        CurvedAnimation(parent: widget.animation, curve: Curves.easeOutCubic);
    _position = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -1),
    ).animate(_curve);
  }

  @override
  void dispose() {
    _curve.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(position: _position, child: widget.child);
  }
}
