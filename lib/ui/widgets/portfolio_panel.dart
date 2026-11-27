import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

/// Shared content surface for About, Experience and Contact.
///
/// Keeps cards on the same radius, border and padding scale so the pages read
/// as one product instead of three independently styled screens.
class PortfolioPanel extends StatelessWidget {
  const PortfolioPanel({
    super.key,
    required this.child,
    this.padding,
    this.accent,
    this.elevated = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? accent;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final Color border = accent == null
        ? kBorder
        : Color.alphaBlend(accent!.withValues(alpha: 0.45), kBorder);
    final BorderRadius radius = BorderRadius.circular(12);

    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(s24),
      decoration: BoxDecoration(
        color: elevated ? kSurfaceElevated : kSurface,
        borderRadius: radius,
        border: Border.all(color: border),
      ),
      child: child,
    );
  }
}

/// Small gold eyebrow with a leading rule, used above panel content.
class SectionLabel extends StatelessWidget {
  const SectionLabel({
    super.key,
    required this.text,
    this.color,
    this.showRule = true,
  });

  final String text;
  final Color? color;
  final bool showRule;

  @override
  Widget build(BuildContext context) {
    final Color tint = color ?? kGold;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (showRule) ...<Widget>[
          Container(width: s16, height: s2, color: tint),
          const SizedBox(width: s8),
        ],
        Flexible(
          child: Text(
            text.toUpperCase(),
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: tint,
                  letterSpacing: 2.4,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
          ),
        ),
      ],
    );
  }
}
