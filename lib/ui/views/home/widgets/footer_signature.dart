import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

class FooterSignature extends StatelessWidget {
  const FooterSignature({
    super.key,
    required this.scrollToUp,
    this.alignEnd = false,
  });

  final VoidCallback? scrollToUp;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final CrossAxisAlignment alignment =
        alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton(
          onPressed: scrollToUp,
          tooltip: ksBackToTop,
          icon: const Icon(Icons.keyboard_arrow_up),
          color: kInkMuted,
          hoverColor: kGold.withValues(alpha: 0.12),
          focusColor: kGold.withValues(alpha: 0.16),
          iconSize: s24,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Flexible(
              child: Text(
                ksMadeWith,
                style: textTheme.bodySmall!.copyWith(color: kInkMuted),
              ),
            ),
            const SizedBox(width: s4),
            Icon(Icons.favorite_rounded, color: kCoral, size: s12),
          ],
        ),
        const SizedBox(height: s4),
        Text(
          ksCC,
          style: textTheme.bodySmall!.copyWith(
            color: kInkSubtle,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
