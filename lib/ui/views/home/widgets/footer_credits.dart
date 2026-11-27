import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/layout_adapter_ex.dart';
import 'package:personal_portfolio/extensions/string_ex.dart';
import 'package:personal_portfolio/extensions/widget_ex.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

class FooterCredits extends StatelessWidget {
  const FooterCredits({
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
          Text(
            ksInspiredFrom.toUpperCase(),
            style: theme.bodySmall!.copyWith(
              color: kInkSubtle,
              fontSize: context.adaptive(10, 11),
              letterSpacing: 1.2,
            ),
          ),
          verticalSpaceSmall,
          _buildCreditRow(
            name: ksYelwinoo,
            link: ksYelwinooLink,
            theme: theme,
          ),
          verticalSpaceTiny,
          _buildCreditRow(
            name: ksDavid,
            link: ksDavidLink,
            theme: theme,
          ),
        ].addColumn(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min));
  }

  Widget _buildCreditRow({
    required String name,
    required String link,
    required TextTheme theme,
  }) {
    return <Widget>[
      Icon(Icons.star_outline, size: 16, color: kGold),
      horizontalSpaceSmall,
      Text(
        name,
        style: theme.bodyMedium!.copyWith(
          color: kInkMuted,
        ),
      ),
    ]
        .addRow(mainAxisSize: MainAxisSize.min)
        .addInkWell(onTap: link.launchWebsite);
  }
}
