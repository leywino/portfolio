import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

class MenuItem extends StatelessWidget {
  const MenuItem({
    super.key,
    required this.label,
    this.isHovered = false,
    this.isActive = false,
    required this.index,
    required this.height,
    required this.onTap,
    this.onHoverChanged,
  });
  final String label;
  final bool isHovered;
  final bool isActive;
  final ValueChanged<bool>? onHoverChanged;
  final int index;
  final double height;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool reduceMotion = context.reduceMotion;
    final Duration duration = reduceMotion ? Duration.zero : duration100;

    TextStyle? menuLabelStyle = context.adaptive<TextStyle?>(
      textTheme.bodyLarge,
      textTheme.titleMedium,
      // md: Theme.of(context).textTheme.titleSmall,
    );
    TextStyle? hoverMenuLabelStyle = context.adaptive<TextStyle?>(
      textTheme.titleSmall,
      textTheme.headlineSmall,
      // md: Theme.of(context).textTheme.titleMedium,
    );
    double stickWidth = context.adaptive<double>(
      s50,
      s100,
      // md: s70,
    );
    final Widget row = <Widget>[
      AnimatedContainer(
        duration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: isHovered ? stickWidth : (isActive ? s16 : s0),
        height: s3,
        decoration: BoxDecoration(
          color: kGold,
          borderRadius: BorderRadius.circular(s5),
        ),
      ),
      horizontalSpaceMedium,
      AnimatedDefaultTextStyle(
        style: isHovered
            ? textTheme.bodyLarge!.copyWith(
                fontWeight: FontWeight.bold,
                color: isActive ? kGold : null,
              )
            : textTheme.bodySmall!.copyWith(
                color: isActive ? kGold : null,
              ),
        duration: duration,
        child: Text('${index + 1}'.prefixZero())
            .addOpacity(opacity: isHovered || isActive ? s1 : 0.6),
      ),
      horizontalSpaceMedium,
      Flexible(
        child: AnimatedDefaultTextStyle(
          style: (isHovered ? hoverMenuLabelStyle! : menuLabelStyle!)
              .copyWith(color: isActive ? kGold : null),
          duration: duration,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
          ).addOpacity(opacity: isHovered || isActive ? s1 : 0.75),
        ),
      ),
    ]
        .addRow()
        .addContainer(
          decoration: const BoxDecoration(
            border: Border(),
          ),
        )
        .addSizedBox(width: double.infinity, height: height)
        .addInkWell(
          onTap: onTap,
          cursor: SystemMouseCursors.click,
          focusColor: kGold.withValues(alpha: 0.18),
        );

    return Semantics(
      selected: isActive,
      child: MouseRegion(
        onEnter: (_) => onHoverChanged?.call(true),
        onExit: (_) => onHoverChanged?.call(false),
        child: row,
      ),
    );
  }
}
