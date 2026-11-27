import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/context_ex.dart';

class TranslateOnHover extends StatefulWidget {
  final Widget child;
  final double? x;
  final double? y;

  const TranslateOnHover({super.key, required this.child, this.x, this.y});

  @override
  State<TranslateOnHover> createState() => _TranslateOnHoverState();
}

class _TranslateOnHoverState extends State<TranslateOnHover> {
  static const Duration _duration = Duration(milliseconds: 200);

  late Matrix4 _hoverTransform;
  final Matrix4 _restTransform = Matrix4.identity();
  bool _hovering = false;

  @override
  void initState() {
    super.initState();
    _buildTransform();
  }

  @override
  void didUpdateWidget(covariant TranslateOnHover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.x != widget.x || oldWidget.y != widget.y) {
      _buildTransform();
    }
  }

  void _buildTransform() {
    _hoverTransform = Matrix4.identity()
      ..translateByDouble(widget.x ?? 0, widget.y ?? 0, 0, 1);
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = context.reduceMotion;

    return MouseRegion(
      onEnter: (_) => _setHovering(true),
      onExit: (_) => _setHovering(false),
      child: AnimatedContainer(
        duration: reduceMotion ? Duration.zero : _duration,
        transform:
            _hovering && !reduceMotion ? _hoverTransform : _restTransform,
        child: widget.child,
      ),
    );
  }

  void _setHovering(bool hover) {
    if (_hovering == hover || !mounted) return;
    setState(() => _hovering = hover);
  }
}
