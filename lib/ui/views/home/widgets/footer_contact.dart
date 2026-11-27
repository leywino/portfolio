import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_panel.dart';

class FooterContact extends StatelessWidget {
  const FooterContact({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final kFooterTextStyle = TextStyle(
      fontFamily: "JetBrainsMono",
      color: kInkMuted,
    );

    return DefaultTextStyle(
      style: kFooterTextStyle,
      child: <Widget>[
        const SectionLabel(text: ksContactInfo),
        _buildContactRow(
          icon: Icons.mail_outline,
          text: ksEmail,
          onTap: ksEmail.launchEmail,
          theme: theme,
          context: context,
        ),
        _buildContactRow(
          icon: Icons.phone_outlined,
          text: ksPhone,
          onTap: null,
          theme: theme,
          context: context,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Wrap(
            spacing: 12,
            children: ksSocialMedia.map((media) {
              return IconButton(
                onPressed: media.link.launchWebsite,
                icon: media.icon,
                color: kInk,
                splashRadius: 20,
                hoverColor: kGold.withValues(alpha: 0.12),
                tooltip: media.label,
              );
            }).toList(),
          ),
        ),
      ].addColumn(
          crossAxisAlignment: context.adaptive(
              CrossAxisAlignment.start, CrossAxisAlignment.start),
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min),
    );
  }

  Widget _buildContactRow({
    required IconData icon,
    required String text,
    void Function()? onTap,
    required TextTheme theme,
    required BuildContext context,
  }) {
    final row = <Widget>[
      Icon(icon, color: kGold, size: 18),
      horizontalSpaceSmall,
      // Flexible so long values (email/phone) wrap instead of overflowing on
      // very narrow screens or with large text scaling.
      Flexible(
        child: SelectableText(
          text,
          style: theme.bodyMedium!.copyWith(
            color: kInkMuted,
            fontFamily: 'JetBrainsMono',
          ),
        ),
      ),
    ].addRow(
      mainAxisSize: MainAxisSize.min,
    );

    return onTap != null ? row.addInkWell(onTap: onTap) : row;
  }
}
