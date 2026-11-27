import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/context_ex.dart';
import 'package:personal_portfolio/ui/widgets/mouse_transforms/scale_on_hover.dart';
import 'package:personal_portfolio/ui/widgets/mouse_transforms/translate_on_hover.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';

class CustomButton extends StatefulWidget {
  final VoidCallback onTap;
  final String text;
  final Color defaultBackgroundColor;
  final Color defaultBorderColor;
  final Color defaultTextColor;
  final Color defaultBoxShadowColor;
  final Color hoverBackgroundColor;
  final Color hoverTextColor;
  final double scaleOnHover;
  final double translateYOnHover;

  const CustomButton({
    super.key,
    required this.onTap,
    this.text = 'Button',
    this.defaultBackgroundColor = const Color(0xFF221E1A),
    this.defaultBorderColor = const Color(0xFFE8B04B),
    this.defaultTextColor = const Color(0xFFF5EFE6),
    this.defaultBoxShadowColor = const Color(0xFFE8B04B),
    this.hoverBackgroundColor = const Color(0xFFE8B04B),
    this.hoverTextColor = const Color(0xFF16130F),
    this.scaleOnHover = 1.03,
    this.translateYOnHover = -5.0,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  static const TextStyle _desktopTextStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
  );
  static const TextStyle _mobileTextStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
  );
  static const EdgeInsets _desktopPadding =
      EdgeInsets.symmetric(horizontal: 40, vertical: 8);
  static const EdgeInsets _tabletPadding =
      EdgeInsets.symmetric(horizontal: 24, vertical: 10);
  static const EdgeInsets _mobilePadding =
      EdgeInsets.symmetric(horizontal: 18, vertical: 11);
  static const Duration _hoverDuration = Duration(milliseconds: 200);

  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final TextStyle textStyle = getValueForScreenType<TextStyle>(
      context: context,
      desktop: _desktopTextStyle,
      mobile: _mobileTextStyle,
    );

    final EdgeInsets padding = getValueForScreenType<EdgeInsets>(
      context: context,
      desktop: _desktopPadding,
      tablet: _tabletPadding,
      mobile: _mobilePadding,
    );
    final bool reduceMotion = context.reduceMotion;

    return Semantics(
      button: true,
      label: widget.text,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => _setHovering(true),
        onExit: (_) => _setHovering(false),
        child: GestureDetector(
          onTap: widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: TranslateOnHover(
            y: widget.translateYOnHover,
            child: ScaleOnHover(
              scale: widget.scaleOnHover,
              child: AnimatedContainer(
                duration: reduceMotion ? Duration.zero : _hoverDuration,
                curve: Curves.easeInOut,
                // Guarantees a comfortable touch target on phones while
                // preserving the larger desktop proportions.
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                padding: padding,
                decoration: BoxDecoration(
                  color: _isHovering
                      ? widget.hoverBackgroundColor
                      : widget.defaultBackgroundColor,
                  border: Border.all(
                    color: _isHovering
                        ? widget.hoverBackgroundColor
                        : widget.defaultBorderColor,
                    width: 2,
                  ),
                  boxShadow: _isHovering
                      ? null
                      : <BoxShadow>[
                          BoxShadow(
                            color: widget.defaultBoxShadowColor,
                            offset: const Offset(-4, 4),
                            blurRadius: 0,
                            spreadRadius: 0,
                          ),
                        ],
                ),
                child: Text(
                  widget.text,
                  textAlign: TextAlign.center,
                  style: textStyle.copyWith(
                    color: _isHovering
                        ? widget.hoverTextColor
                        : widget.defaultTextColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _setHovering(bool hovering) {
    if (_isHovering == hovering || !mounted) return;
    setState(() => _isHovering = hovering);
  }
}
