import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/app/app.dart';
import 'package:personal_portfolio/extensions/context_ex.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';
import 'package:personal_portfolio/ui/widgets/content_container.dart';
import 'package:personal_portfolio/ui/widgets/custom_button.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_navigation.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_panel.dart';
import 'package:personal_portfolio/ui/widgets/reveal_on_scroll.dart';

/// Responsive About page body. Rendered inside the shared [Wrapper] chrome,
/// so it offsets its content for the transparent app bar and scrolls.
class AboutContent extends StatefulWidget {
  const AboutContent({super.key});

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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion && !_headingController.isCompleted) {
      _headingController.value = 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final DeviceScreenType deviceType =
        getDeviceType(MediaQuery.sizeOf(context));
    final bool isDesktop = deviceType == DeviceScreenType.desktop;
    final bool isMobile = deviceType == DeviceScreenType.mobile;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: kPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ContentContainer(
            padding: EdgeInsets.only(
              top: s120,
              bottom: isMobile ? s56 : s80,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionLabel(text: 'Profile'),
                const SizedBox(height: s16),
                Semantics(
                  header: true,
                  child: AnimatedTextSlideBoxTransition(
                    controller: _headingController,
                    text: ksAboutMe,
                    boxColor: kGold,
                    coverColor: kGround,
                    textStyle: (isDesktop
                            ? textTheme.displaySmall
                            : textTheme.headlineMedium)
                        ?.copyWith(color: kInk),
                  ),
                ),
                const SizedBox(height: s20),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Text(
                    ksAboutIntro,
                    hyphens: Hyphens.hidden,
                    style: _bodyStyle(textTheme, isMobile)?.copyWith(
                      color: kInk,
                      fontSize: isMobile ? 15 : 17,
                      height: 1.7,
                    ),
                  ),
                ),
                const SizedBox(height: s48),
                Divider(color: kBorder, height: s2),
                const SizedBox(height: s48),
                RevealOnScroll(
                  delay: const Duration(milliseconds: 60),
                  child: isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                                flex: 5,
                                child: _buildApproach(textTheme, isMobile)),
                            const SizedBox(width: s64),
                            Expanded(
                                flex: 4,
                                child: _buildSkillsCard(textTheme, isMobile)),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _buildApproach(textTheme, isMobile),
                            const SizedBox(height: s32),
                            _buildSkillsCard(textTheme, isMobile),
                          ],
                        ),
                ),
                const SizedBox(height: s40),
                RevealOnScroll(
                  delay: const Duration(milliseconds: 100),
                  child: _buildCtaCard(textTheme, isMobile, isDesktop),
                ),
              ],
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
      height: 1.75,
    );
  }

  Widget _buildApproach(TextTheme textTheme, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionLabel(text: ksAboutApproachTitle),
        const SizedBox(height: s16),
        Text(
          ksAboutApproachBody,
          hyphens: Hyphens.hidden,
          style: _bodyStyle(textTheme, isMobile)?.copyWith(color: kInk),
        ),
      ],
    );
  }

  Widget _buildSkillsCard(TextTheme textTheme, bool isMobile) {
    return PortfolioPanel(
      accent: kSage,
      padding: EdgeInsets.all(isMobile ? s20 : s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionLabel(text: ksAboutSkillsTitle, color: kSage),
          const SizedBox(height: s20),
          for (final MapEntry<String, List<String>> group
              in ksAboutSkillGroups.entries) ...<Widget>[
            Text(
              group.key.toUpperCase(),
              style: textTheme.bodySmall?.copyWith(
                color: kInkSubtle,
                letterSpacing: 1.8,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
            const SizedBox(height: s10),
            Wrap(
              spacing: s8,
              runSpacing: s8,
              children: <Widget>[
                for (final String skill in group.value)
                  _buildSkillChip(textTheme, skill),
              ],
            ),
            if (group.key != ksAboutSkillGroups.keys.last)
              const SizedBox(height: s18),
          ],
        ],
      ),
    );
  }

  Widget _buildCtaCard(
    TextTheme textTheme,
    bool isMobile,
    bool isDesktop,
  ) {
    final Widget copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionLabel(text: ksAboutCtaTitle),
        const SizedBox(height: s10),
        Text(
          ksAboutCtaBody,
          hyphens: Hyphens.hidden,
          style: _bodyStyle(textTheme, isMobile),
        ),
      ],
    );

    final Widget actions = Wrap(
      spacing: s16,
      runSpacing: s16,
      children: <Widget>[
        CustomButton(
          onTap: () => PortfolioNavigation.to(context, Routes.projectsView),
          text: ksViewProjects,
          defaultBorderColor: kInk,
          defaultBoxShadowColor: kInk,
          defaultTextColor: kInk,
          hoverBackgroundColor: kInk,
          hoverTextColor: kGround,
        ),
        CustomButton(
          onTap: () => PortfolioNavigation.to(context, Routes.contactView),
          text: ksGetInTouch,
        ),
      ],
    );

    return PortfolioPanel(
      accent: kGold,
      padding: EdgeInsets.all(isMobile ? s20 : s32),
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(child: copy),
                const SizedBox(width: s40),
                actions,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                copy,
                const SizedBox(height: s24),
                actions,
              ],
            ),
    );
  }

  Widget _buildSkillChip(TextTheme textTheme, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: s10, vertical: s6),
      decoration: BoxDecoration(
        color: kSage.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: kSage.withValues(alpha: 0.38)),
      ),
      child: Text(
        label,
        style: textTheme.bodySmall?.copyWith(
          color: kSage,
          fontFamily: 'JetBrainsMono',
          letterSpacing: 0.6,
          height: 1.2,
        ),
      ),
    );
  }
}
