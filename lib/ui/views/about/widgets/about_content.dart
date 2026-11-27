import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/app/app.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';
import 'package:personal_portfolio/ui/widgets/custom_button.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_navigation.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_panel.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';

/// Responsive About page body. Rendered inside the shared [Wrapper] chrome,
/// so it offsets its content for the transparent app bar and scrolls.
class AboutContent extends StatefulWidget {
  const AboutContent({
    super.key,
    required this.horizontalPadding,
    required this.topPadding,
  });

  final double horizontalPadding;
  final double topPadding;

  @override
  State<AboutContent> createState() => _AboutContentState();
}

class _AboutContentState extends State<AboutContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _headingController;

  @override
  void initState() {
    super.initState();
    _headingController = AnimationController(
      vsync: this,
      duration: duration2000,
    )..forward();
  }

  @override
  void dispose() {
    _headingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DeviceScreenType deviceType =
        getDeviceType(MediaQuery.sizeOf(context));
    final bool isDesktop = deviceType == DeviceScreenType.desktop;
    final bool isMobile = deviceType == DeviceScreenType.mobile;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Widget approach = _buildApproach(textTheme, isMobile);
    final Widget skills = _buildSkillsCard(textTheme, isMobile);
    final Widget cta = _buildCtaCard(textTheme, isMobile);

    return Scaffold(
      backgroundColor: kPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: kdDesktopMaxContentWidth),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  widget.horizontalPadding,
                  widget.topPadding,
                  widget.horizontalPadding,
                  s64,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const SectionLabel(text: 'Profile'),
                    verticalSpaceSmall,
                    AnimatedTextSlideBoxTransition(
                      controller: _headingController,
                      text: ksAboutMe,
                      boxColor: kGold,
                      coverColor: kGround,
                      textStyle: (isDesktop
                              ? textTheme.titleLarge
                              : textTheme.titleSmall)
                          ?.copyWith(color: kInk, letterSpacing: -0.5),
                    ),
                    verticalSpaceMedium,
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Text(
                        ksAboutIntro,
                        hyphens: Hyphens.hidden,
                        style: _bodyStyle(textTheme, isMobile)?.copyWith(
                          color: kInk,
                          fontSize: isMobile ? 14 : 16,
                        ),
                      ),
                    ),
                    verticalSpaceLarge,
                    Divider(color: kBorder, height: s2),
                    verticalSpaceLarge,
                    if (isDesktop)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(flex: 3, child: approach),
                          const SizedBox(width: s48),
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                skills,
                                verticalSpaceLarge,
                                cta,
                              ],
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          approach,
                          verticalSpaceLarge,
                          skills,
                          verticalSpaceLarge,
                          cta,
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  TextStyle? _bodyStyle(TextTheme textTheme, bool isMobile) {
    return (isMobile ? textTheme.bodyMedium : textTheme.bodyLarge)?.copyWith(
      color: kInkMuted,
      fontFamily: 'JetBrainsMono',
      height: 1.8,
    );
  }

  Widget _buildApproach(TextTheme textTheme, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionLabel(text: ksAboutApproachTitle),
        verticalSpaceMedium,
        Text(
          ksAboutApproachBody,
          hyphens: Hyphens.hidden,
          // Directly on the page background: keep the brighter body color for
          // readable contrast rather than the muted panel copy.
          style: _bodyStyle(textTheme, isMobile)?.copyWith(color: kInk),
        ),
      ],
    );
  }

  Widget _buildSkillsCard(TextTheme textTheme, bool isMobile) {
    return PortfolioPanel(
      accent: kSage,
      padding: EdgeInsets.all(isMobile ? s16 : s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionLabel(text: ksAboutSkillsTitle, color: kSage),
          verticalSpaceMedium,
          Wrap(
            spacing: s8,
            runSpacing: s8,
            children: <Widget>[
              for (final String skill in ksAboutSkills)
                _buildSkillChip(textTheme, skill),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCtaCard(TextTheme textTheme, bool isMobile) {
    return PortfolioPanel(
      accent: kGold,
      padding: EdgeInsets.all(isMobile ? s16 : s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionLabel(text: ksAboutCtaTitle),
          verticalSpaceSmall,
          Text(
            ksAboutCtaBody,
            hyphens: Hyphens.hidden,
            style: _bodyStyle(textTheme, isMobile),
          ),
          verticalSpaceLarge,
          Wrap(
            spacing: s16,
            runSpacing: s16,
            children: <Widget>[
              CustomButton(
                onTap: () =>
                    PortfolioNavigation.to(context, Routes.projectsView),
                text: ksViewProjects,
                defaultBorderColor: kInk,
                defaultBoxShadowColor: kInk,
                defaultTextColor: kInk,
                hoverBackgroundColor: kInk,
                hoverTextColor: kGround,
              ),
              CustomButton(
                onTap: () =>
                    PortfolioNavigation.to(context, Routes.contactView),
                text: ksGetInTouch,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSkillChip(TextTheme textTheme, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: s12, vertical: s8),
      decoration: BoxDecoration(
        color: kSage.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: kSage.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: textTheme.bodySmall?.copyWith(
          color: kSage,
          fontFamily: 'JetBrainsMono',
          letterSpacing: 0.8,
          height: 1.2,
        ),
      ),
    );
  }
}
