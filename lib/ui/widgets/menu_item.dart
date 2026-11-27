import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

class MenuItem extends StatelessWidget {
  const MenuItem({
    super.key,
    required this.label,
    this.isHovered = false,
    required this.index,
    required this.height,
    required this.onTap,
  });
  final String label;
  final bool isHovered;
  final int index;
  final double height;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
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
    return <Widget>[
      AnimatedContainer(
        duration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: isHovered ? stickWidth : s0,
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
              )
            : textTheme.bodySmall!,
        duration: duration,
        child: Text('${index + 1}'.prefixZero())
            .addOpacity(opacity: isHovered ? s1 : 0.6),
      ),
      horizontalSpaceMedium,
      Flexible(
        child: AnimatedDefaultTextStyle(
          style: isHovered ? hoverMenuLabelStyle! : menuLabelStyle!,
          duration: duration,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
          ).addOpacity(opacity: isHovered ? s1 : 0.75),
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
        );
  }
}
