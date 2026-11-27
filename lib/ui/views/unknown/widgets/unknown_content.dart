import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/app/app.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/custom_button.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_navigation.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';

/// Responsive 404 body shared by the desktop, tablet and mobile variants.
class UnknownContent extends StatelessWidget {
  const UnknownContent({super.key});

  static final TextStyle _mobileTitle = TextStyle(
    color: kWhite,
    fontSize: 64,
    fontWeight: FontWeight.w800,
    height: 1,
    letterSpacing: 12,
  );
  static final TextStyle _tabletTitle = TextStyle(
    color: kWhite,
    fontSize: 72,
    fontWeight: FontWeight.w800,
    height: 1,
    letterSpacing: 16,
  );
  static final TextStyle _desktopTitle = TextStyle(
    color: kWhite,
    fontSize: 80,
    fontWeight: FontWeight.w800,
    height: 0.95,
    letterSpacing: 20,
  );
  static final TextStyle _mobileLabel = TextStyle(
    color: kWhite,
    fontSize: 14,
    letterSpacing: 6,
    wordSpacing: 4,
  );
  static final TextStyle _tabletLabel = TextStyle(
    color: kWhite,
    fontSize: 18,
    letterSpacing: 12,
    wordSpacing: 6,
  );
  static final TextStyle _desktopLabel = TextStyle(
    color: kWhite,
    fontSize: 20,
    letterSpacing: 20,
    wordSpacing: 10,
  );

  @override
  Widget build(BuildContext context) {
    final TextStyle titleStyle = getValueForScreenType<TextStyle>(
      context: context,
      mobile: _mobileTitle,
      tablet: _tabletTitle,
      desktop: _desktopTitle,
    );
    final TextStyle labelStyle = getValueForScreenType<TextStyle>(
      context: context,
      mobile: _mobileLabel,
      tablet: _tabletLabel,
      desktop: _desktopLabel,
    );

    return Scaffold(
      backgroundColor: kPrimary,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double minContentHeight =
                constraints.maxHeight > s64 ? constraints.maxHeight - s64 : 0;

            // Keeps a centered 404 on tall screens while allowing short
            // landscape windows and large text scaling to scroll instead of
            // overflowing.
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: s24,
                vertical: s32,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minContentHeight),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        '404',
                        textAlign: TextAlign.center,
                        style: titleStyle,
                      ),
                      verticalSpaceSmall,
                      Text(
                        'PAGE NOT FOUND',
                        textAlign: TextAlign.center,
                        style: labelStyle,
                      ),
                      verticalSpaceLarge,
                      CustomButton(
                        onTap: () => PortfolioNavigation.to(
                          context,
                          Routes.home,
                        ),
                        text: ksBackHome,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
