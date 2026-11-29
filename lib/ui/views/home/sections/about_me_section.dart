import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/app/app.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:personal_portfolio/ui/widgets/content_container.dart';
import 'package:personal_portfolio/ui/widgets/custom_button.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_navigation.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_panel.dart';
import 'package:personal_portfolio/ui/widgets/reveal_on_scroll.dart';

class AboutMeSection extends StatelessWidget {
  const AboutMeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final DeviceScreenType deviceType =
        getDeviceType(MediaQuery.sizeOf(context));
    final bool isDesktop = deviceType == DeviceScreenType.desktop;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Widget heading = Text(
      ksAboutMe,
      style: (isDesktop ? textTheme.displaySmall : textTheme.headlineMedium)
          ?.copyWith(color: kInk),
    );

    final Widget body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Text(
            ksAboutMeDescription,
            // Never inject hyphen glyphs into prose; long words wrap whole.
            hyphens: Hyphens.hidden,
            style: textTheme.bodyLarge!.copyWith(
              color: kInkMuted,
              height: 1.8,
            ),
          ),
        ),
        const SizedBox(height: s28),
        CustomButton(
          onTap: () => PortfolioNavigation.to(context, Routes.aboutView),
          text: ksMoreAboutMe,
        ),
      ],
    );

    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: kBorder)),
      ),
      child: ContentContainer(
        padding: EdgeInsets.only(
          top: isDesktop ? s72 : s48,
          bottom: isDesktop ? s80 : s56,
        ),
        child: RevealOnScroll(
          rise: s32,
          child: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const SectionLabel(text: 'About'),
                          const SizedBox(height: s16),
                          heading,
                          const SizedBox(height: s28),
                          Container(
                            constraints: const BoxConstraints(maxWidth: 300),
                            padding: const EdgeInsets.only(left: s16),
                            decoration: BoxDecoration(
                              border: Border(
                                left: BorderSide(color: kGold, width: s2),
                              ),
                            ),
                            child: Text(
                              ksAboutPullQuote,
                              style: textTheme.bodyMedium!.copyWith(
                                color: kInkMuted,
                                height: 1.7,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: s64),
                    Expanded(flex: 6, child: body),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SectionLabel(text: 'About'),
                    const SizedBox(height: s16),
                    heading,
                    const SizedBox(height: s20),
                    body,
                  ],
                ),
        ),
      ),
    );
  }
}
