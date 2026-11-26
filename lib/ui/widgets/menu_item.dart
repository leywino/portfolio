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
    TextStyle? menuLabelStyle = context.adaptive<TextStyle?>(
      Theme.of(context).textTheme.bodyLarge,
      Theme.of(context).textTheme.titleMedium,
      // md: Theme.of(context).textTheme.titleSmall,
    );
    TextStyle? hoverMenuLabelStyle = context.adaptive<TextStyle?>(
      Theme.of(context).textTheme.titleSmall,
      Theme.of(context).textTheme.headlineSmall,
      // md: Theme.of(context).textTheme.titleMedium,
    );
    double stickWidth = context.adaptive<double>(
      s50,
      s100,
      // md: s70,
    );
    return <Widget>[
      AnimatedContainer(
        duration: const Duration(milliseconds: 220),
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
            ? Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                )
            : Theme.of(context).textTheme.bodySmall!,
        duration: duration100,
        child: Text('${index + 1}'.prefixZero())
            .addOpacity(opacity: isHovered ? s1 : 0.6),
      ),
      horizontalSpaceMedium,
      Flexible(
        child: AnimatedDefaultTextStyle(
          style: isHovered ? hoverMenuLabelStyle! : menuLabelStyle!,
          duration: duration100,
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
        .addInkWell(onTap: onTap);
  }
}
