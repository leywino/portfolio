import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

/// Hover artwork for the menu: a tilted wallpaper plate with a colour block
/// that grows behind it.
///
/// The slide and colour animations are built once in [State] rather than in
/// the widget constructor, so hover rebuilds never leak a new
/// [CurvedAnimation] listener.
class VanGoghImage extends StatefulWidget {
  const VanGoghImage({
    super.key,
    required this.hoveredIndex,
    required this.animation,
    required this.images,
    required this.coloredBoxAnimation,
  });

  final int hoveredIndex;
  final Animation<double> animation;
  final Animation<double> coloredBoxAnimation;
  final List<ImageProvider> images;

  @override
  State<VanGoghImage> createState() => _VanGoghImageState();
}

class _VanGoghImageState extends State<VanGoghImage> {
  late CurvedAnimation _slideCurve;
  late CurvedAnimation _colorCurve;
  late Animation<Offset> _slideLeftAnimation;

  static final Tween<Offset> _slideTween = Tween<Offset>(
    begin: const Offset(1.3, 0),
    end: const Offset(0.2, 0),
  );

  @override
  void initState() {
    super.initState();
    _buildAnimations();
  }

  @override
  void didUpdateWidget(covariant VanGoghImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation == widget.animation &&
        oldWidget.coloredBoxAnimation == widget.coloredBoxAnimation) {
      return;
    }
    _disposeAnimations();
    _buildAnimations();
  }

  void _buildAnimations() {
    _slideCurve = CurvedAnimation(
      parent: widget.animation,
      curve: Curves.easeInOut,
    );
    _slideLeftAnimation = _slideTween.animate(_slideCurve);
    _colorCurve = CurvedAnimation(
      parent: widget.coloredBoxAnimation,
      curve: Curves.easeInOut,
    );
  }

  void _disposeAnimations() {
    _slideCurve.dispose();
    _colorCurve.dispose();
  }

  @override
  void dispose() {
    _disposeAnimations();
    super.dispose();
  }

  ImageProvider? get _hoveredImage {
    final int index = widget.hoveredIndex;
    if (index < 0 || index >= widget.images.length) return null;
    return widget.images[index];
  }

  @override
  Widget build(BuildContext context) {
    final bool hasHover = _hoveredImage != null;
    final double plateHeight = context.percentHeight(s40);
    final double plateWidth = context.adaptive<double>(
      context.percentWidth(s60),
      context.percentWidth(s30),
    );

    return SizedBox(
      width: context.adaptive<double>(
        context.percentWidth(s80),
        context.percentWidth(s50),
      ),
      height: context.percentHeight(s50),
      child: Stack(
        children: <Widget>[
          SlideTransition(
            position: _slideLeftAnimation,
            child: SizedBox(
              width: context.adaptive<double>(
                context.percentWidth(s80),
                context.percentWidth(s50),
              ),
              height: context.percentHeight(s50),
              child: Stack(
                children: <Widget>[
                  Positioned(
                    left: s0,
                    bottom: s0,
                    child: !hasHover
                        ? noSpace
                        : AnimatedBuilder(
                            animation: _colorCurve,
                            builder: (BuildContext context, Widget? child) {
                              return Container(
                                width: context.percentWidth(s30) *
                                    _colorCurve.value,
                                height: context.percentHeight(s30),
                                color: kMenuColors[widget.hoveredIndex],
                              );
                            },
                          ),
                  ),
                  Positioned(
                    left: context.percentWidth(s5),
                    bottom: context.percentHeight(s5),
                    child: !hasHover
                        ? noSpace
                        : Transform(
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.001)
                              ..rotateY(0.4),
                            alignment: Alignment.centerLeft,
                            child: RepaintBoundary(
                              child: Container(
                                height: plateHeight,
                                width: plateWidth,
                                decoration: BoxDecoration(
                                  color: kSurfaceElevated,
                                  image: DecorationImage(
                                    image: _hoveredImage!,
                                    fit: BoxFit.cover,
                                    // Missing art must not surface as an
                                    // unhandled image error; the plate simply
                                    // keeps its flat surface colour.
                                    onError: (Object error,
                                        StackTrace? stackTrace) {},
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
