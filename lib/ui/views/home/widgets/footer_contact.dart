import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_panel.dart';

class FooterContact extends StatelessWidget {
  const FooterContact({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const SectionLabel(text: ksContactInfo),
        const SizedBox(height: s12),
        const _EmailRow(),
        const SizedBox(height: s4),
        _PhoneRow(textTheme: textTheme),
        const SizedBox(height: s8),
        Wrap(
          spacing: 0,
          runSpacing: 0,
          children: <Widget>[
            for (final media in ksSocialMedia)
              IconButton(
                onPressed: media.link.launchWebsite,
                icon: media.icon,
                color: kInkMuted,
                hoverColor: kGold.withValues(alpha: 0.12),
                focusColor: kGold.withValues(alpha: 0.16),
                tooltip: media.label,
              ),
          ],
        ),
      ],
    );
  }
}

class _EmailRow extends StatefulWidget {
  const _EmailRow();

  @override
  State<_EmailRow> createState() => _EmailRowState();
}

class _EmailRowState extends State<_EmailRow> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bool active = _hovered || _focused;

    return Semantics(
      link: true,
      label: 'Email $ksEmail',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: ksEmail.launchEmail,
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
                  Icons.mail_outline,
                  color: active ? kGold : kInkMuted,
                  size: s18,
                ),
                const SizedBox(width: s10),
                Flexible(
                  child: Text(
                    ksEmail,
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          color: active ? kGold : kInk,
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

class _PhoneRow extends StatelessWidget {
  const _PhoneRow({required this.textTheme});

  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: s44),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.phone_outlined, color: kInkMuted, size: s18),
          const SizedBox(width: s10),
          Flexible(
            child: SelectableText(
              ksPhone,
              style: textTheme.bodyMedium!.copyWith(color: kInkMuted),
            ),
          ),
        ],
      ),
    );
  }
}
