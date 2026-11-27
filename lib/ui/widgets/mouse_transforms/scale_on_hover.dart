import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/context_ex.dart';

class ScaleOnHover extends StatefulWidget {
  final double scale;
  final Widget child;

  const ScaleOnHover({super.key, required this.child, this.scale = 1.1});

  @override
  State<ScaleOnHover> createState() => _ScaleOnHoverState();
}

class _ScaleOnHoverState extends State<ScaleOnHover> {
  static const Duration _duration = Duration(milliseconds: 350);

  late Matrix4 _scaledTransform;
  final Matrix4 _restTransform = Matrix4.identity();
  bool _hovering = false;

  @override
  void initState() {
    super.initState();
    _buildTransform();
  }

  @override
  void didUpdateWidget(covariant ScaleOnHover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scale != widget.scale) _buildTransform();
  }

  void _buildTransform() {
    _scaledTransform = Matrix4.identity()
      ..scaleByDouble(widget.scale, widget.scale, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = context.reduceMotion;

    return MouseRegion(
      onEnter: (_) => _setHovering(true),
      onExit: (_) => _setHovering(false),
      child: AnimatedContainer(
        duration: reduceMotion ? Duration.zero : _duration,
        curve: Curves.easeOutCirc,
        transform:
            _hovering && !reduceMotion ? _scaledTransform : _restTransform,
        child: widget.child,
      ),
    );
  }

  void _setHovering(bool hover) {
    if (_hovering == hover || !mounted) return;
    setState(() => _hovering = hover);
  }
}
