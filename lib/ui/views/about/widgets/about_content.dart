import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/app/app.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';
import 'package:personal_portfolio/ui/widgets/custom_button.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_navigation.dart';
import 'package:responsive_builder/responsive_builder.dart';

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
                    AnimatedTextSlideBoxTransition(
                      controller: _headingController,
                      text: ksAboutMe,
                      boxColor: kWhite,
                      coverColor: kPrimary,
                      textStyle: (isDesktop
                              ? textTheme.titleLarge
                              : textTheme.titleSmall)
                          ?.copyWith(color: kWhite),
                    ),
                    verticalSpaceMedium,
                    Text(
                      ksAboutIntro,
                      hyphens: Hyphens.hidden,
                      style: _bodyStyle(textTheme, isMobile)?.copyWith(
                        color: kWhite,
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
      color: kLightGray,
      fontFamily: 'JetBrainsMono',
      height: 1.8,
    );
  }

  Widget _buildSectionTitle(
    TextTheme textTheme,
    String title, {
    required bool isMobile,
  }) {
    return Text(
      title.toUpperCase(),
      style: (isMobile ? textTheme.bodyLarge : textTheme.labelLarge)?.copyWith(
        color: kCoralPink,
        fontFamily: 'JetBrainsMono',
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildApproach(TextTheme textTheme, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _buildSectionTitle(textTheme, ksAboutApproachTitle, isMobile: isMobile),
        verticalSpaceMedium,
        Text(
          ksAboutApproachBody,
          hyphens: Hyphens.hidden,
          // Directly on the page background: use the brighter body color for
          // readable contrast rather than the muted card color.
          style: _bodyStyle(textTheme, isMobile)?.copyWith(color: kWhite),
        ),
      ],
    );
  }

  Widget _buildSkillsCard(TextTheme textTheme, bool isMobile) {
    return _buildCard(
      isMobile: isMobile,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildSectionTitle(textTheme, ksAboutSkillsTitle, isMobile: isMobile),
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
    return _buildCard(
      isMobile: isMobile,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildSectionTitle(textTheme, ksAboutCtaTitle, isMobile: isMobile),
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
                defaultBorderColor: kWhite,
                defaultBoxShadowColor: kWhite,
                defaultTextColor: kWhite,
                hoverBackgroundColor: kWhite,
                hoverTextColor: kPrimary,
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
        color: kSecondary.withValues(alpha: 0.10),
        border: Border.all(color: kSecondary),
      ),
      child: Text(
        label,
        style: textTheme.bodySmall?.copyWith(
          color: kSecondary,
          fontFamily: 'JetBrainsMono',
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildCard({required bool isMobile, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? s16 : s24),
      decoration: BoxDecoration(
        color: kSurface,
        border: Border.all(color: kBorder),
      ),
      child: child,
    );
  }
}
