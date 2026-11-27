import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/string_ex.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

class FooterCredits extends StatelessWidget {
  const FooterCredits({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          ksInspiredFrom.toUpperCase(),
          style: textTheme.bodySmall!.copyWith(
            color: kInkSubtle,
            fontSize: 10,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: s4),
        _CreditLink(name: ksYelwinoo, link: ksYelwinooLink),
        _CreditLink(name: ksDavid, link: ksDavidLink),
      ],
    );
  }
}

class _CreditLink extends StatefulWidget {
  const _CreditLink({required this.name, required this.link});

  final String name;
  final String link;

  @override
  State<_CreditLink> createState() => _CreditLinkState();
}

class _CreditLinkState extends State<_CreditLink> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bool active = _hovered || _focused;

    return Semantics(
      link: true,
      label: widget.name,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.link.launchWebsite,
          onHover: (bool hovered) => setState(() => _hovered = hovered),
          onFocusChange: (bool focused) => setState(() => _focused = focused),
          borderRadius: BorderRadius.circular(4),
          mouseCursor: SystemMouseCursors.click,
          focusColor: kGold.withValues(alpha: 0.12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: s44),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.star_outline,
                  size: s14,
                  color: active ? kGold : kInkSubtle,
                ),
                const SizedBox(width: s8),
                Flexible(
                  child: Text(
                    widget.name,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: active ? kGold : kInkMuted,
                          decoration: active ? TextDecoration.underline : null,
                          decorationColor: kGold,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
