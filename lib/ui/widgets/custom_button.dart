import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/context_ex.dart';
import 'package:personal_portfolio/ui/widgets/mouse_transforms/scale_on_hover.dart';
import 'package:personal_portfolio/ui/widgets/mouse_transforms/translate_on_hover.dart';
import 'package:personal_portfolio/ui/common/constant_colors.dart';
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
    this.scaleOnHover = 1.02,
    this.translateYOnHover = -2.0,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  static const TextStyle _desktopTextStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    height: 1.1,
  );
  static const TextStyle _mobileTextStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    height: 1.1,
  );
  static const EdgeInsets _desktopPadding =
      EdgeInsets.symmetric(horizontal: 40, vertical: 8);
  static const EdgeInsets _tabletPadding =
      EdgeInsets.symmetric(horizontal: 24, vertical: 10);
  static const EdgeInsets _mobilePadding =
      EdgeInsets.symmetric(horizontal: 18, vertical: 11);
  static const Duration _hoverDuration = Duration(milliseconds: 200);

  bool _isHovering = false;
  bool _isFocused = false;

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

    return TranslateOnHover(
      y: widget.translateYOnHover,
      child: ScaleOnHover(
        scale: widget.scaleOnHover,
        child: AnimatedContainer(
          duration: reduceMotion ? Duration.zero : _hoverDuration,
          curve: Curves.easeInOut,
          // Guarantees a comfortable touch target on phones while
          // preserving the larger desktop proportions.
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          decoration: BoxDecoration(
            color: _isHovering
                ? widget.hoverBackgroundColor
                : widget.defaultBackgroundColor,
            border: Border.all(
              color: _isFocused
                  ? (widget.defaultBorderColor == kInk ? kGold : kInk)
                  : _isHovering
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
          // Material sits inside the decorated, animated container so the
          // ink splash is painted above the background and clipped to it.
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              onHover: _setHovering,
              onFocusChange: _setFocused,
              focusColor: Colors.transparent,
              splashColor: widget.hoverBackgroundColor.withValues(alpha: 0.16),
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
              child: Padding(
                padding: padding,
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

  void _setFocused(bool focused) {
    if (_isFocused == focused || !mounted) return;
    setState(() => _isFocused = focused);
  }
}
