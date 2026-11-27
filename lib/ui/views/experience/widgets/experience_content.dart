import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/app/app.dart';
import 'package:personal_portfolio/model/experience_model.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';
import 'package:personal_portfolio/ui/widgets/custom_button.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_navigation.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_panel.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';

/// Responsive Experience timeline body. Rendered inside the shared [Wrapper]
/// chrome, so it offsets its content for the transparent app bar and scrolls.
class ExperienceContent extends StatefulWidget {
  const ExperienceContent({
    super.key,
    required this.experiences,
    required this.horizontalPadding,
    required this.topPadding,
  });

  final List<ExperienceEntry> experiences;
  final double horizontalPadding;
  final double topPadding;

  @override
  State<ExperienceContent> createState() => _ExperienceContentState();
}

class _ExperienceContentState extends State<ExperienceContent>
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
    final bool isMobile = deviceType == DeviceScreenType.mobile;
    final bool isDesktop = deviceType == DeviceScreenType.desktop;
    final TextTheme textTheme = Theme.of(context).textTheme;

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
                    const SectionLabel(text: 'Career'),
                    verticalSpaceSmall,
                    AnimatedTextSlideBoxTransition(
                      controller: _headingController,
                      text: ksExperienceTitle,
                      boxColor: kGold,
                      coverColor: kGround,
                      textStyle: (isDesktop
                              ? textTheme.titleLarge
                              : textTheme.titleSmall)
                          ?.copyWith(color: kInk, letterSpacing: -0.5),
                    ),
                    verticalSpaceMedium,
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Text(
                        ksExperienceIntro,
                        hyphens: Hyphens.hidden,
                        style: _bodyStyle(textTheme, isMobile)?.copyWith(
                          color: kInk,
                          fontSize: isMobile ? 14 : 16,
                        ),
                      ),
                    ),
                    verticalSpaceMassive,
                    for (int index = 0;
                        index < widget.experiences.length;
                        index++)
                      _buildEntry(
                        widget.experiences[index],
                        isLast: index == widget.experiences.length - 1,
                        isMobile: isMobile,
                      ),
                    verticalSpaceMassive,
                    _buildCta(),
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

  static final BoxDecoration _dotDecoration = BoxDecoration(
    shape: BoxShape.circle,
    color: kGold,
    border: Border.all(color: kGround, width: 2),
    boxShadow: <BoxShadow>[
      BoxShadow(color: kGold.withValues(alpha: 0.25), blurRadius: 12),
    ],
  );

  Widget _buildEntry(
    ExperienceEntry entry, {
    required bool isLast,
    required bool isMobile,
  }) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final double railWidth = isMobile ? s20 : s40;
    final double dotSize = isMobile ? s12 : s16;

    // A Stack paints the rail behind the card, so the layout no longer needs
    // IntrinsicHeight (an extra full-subtree measurement on every frame/layout)
    // just to stretch the connector to the card's height.
    return Padding(
      padding: EdgeInsets.only(
        bottom: isLast ? s0 : (isMobile ? s20 : s28),
      ),
      child: Stack(
        children: <Widget>[
          if (!isLast)
            Positioned(
              left: railWidth / 2 - s1,
              top: dotSize,
              bottom: 0,
              child: Container(width: s2, color: kBorder),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: railWidth,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: _dotDecoration,
                  ),
                ),
              ),
              SizedBox(width: isMobile ? s8 : s12),
              Expanded(
                child: _buildEntryCard(entry, textTheme, isMobile),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEntryCard(
    ExperienceEntry entry,
    TextTheme textTheme,
    bool isMobile,
  ) {
    return PortfolioPanel(
      padding: EdgeInsets.all(isMobile ? s16 : s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(width: s12, height: s2, color: kGold),
              const SizedBox(width: s8),
              Expanded(
                child: Text(
                  entry.period.toUpperCase(),
                  style: textTheme.bodySmall?.copyWith(
                    color: kGold,
                    fontFamily: 'JetBrainsMono',
                    letterSpacing: 2.4,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          verticalSpaceSmall,
          Text(
            entry.role,
            style: (isMobile ? textTheme.bodyLarge : textTheme.labelLarge)
                ?.copyWith(
              color: kInk,
              fontSize: isMobile ? 18 : 24,
              height: 1.2,
              fontWeight: FontWeight.w700,
              fontFamily: 'JetBrainsMono',
            ),
          ),
          verticalSpaceTiny,
          Text(
            entry.organization,
            style: textTheme.bodyMedium?.copyWith(
              color: kSage,
              fontFamily: 'JetBrainsMono',
              fontWeight: FontWeight.w600,
            ),
          ),
          verticalSpaceMedium,
          Text(
            entry.summary,
            hyphens: Hyphens.hidden,
            style: _bodyStyle(textTheme, isMobile),
          ),
          if (entry.highlights.isNotEmpty) ...<Widget>[
            verticalSpaceMedium,
            for (final String highlight in entry.highlights)
              _buildHighlight(highlight, textTheme, isMobile),
          ],
          if (entry.tags.isNotEmpty) ...<Widget>[
            verticalSpaceMedium,
            Wrap(
              spacing: s8,
              runSpacing: s8,
              children: <Widget>[
                for (final String tag in entry.tags) _buildTag(textTheme, tag),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHighlight(
    String text,
    TextTheme textTheme,
    bool isMobile,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: s8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(top: isMobile ? s8 : s10),
            child: Container(
              width: s6,
              height: s6,
              color: kGold,
            ),
          ),
          const SizedBox(width: s10),
          Expanded(
            child: Text(
              text,
              hyphens: Hyphens.hidden,
              style: _bodyStyle(textTheme, isMobile),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(TextTheme textTheme, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: s10, vertical: s5),
      decoration: BoxDecoration(
        color: kSage.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(4),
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

  Widget _buildCta() {
    return Wrap(
      spacing: s16,
      runSpacing: s16,
      children: <Widget>[
        CustomButton(
          onTap: () => PortfolioNavigation.to(context, Routes.projectsView),
          text: ksViewProjects,
        ),
        CustomButton(
          onTap: () => PortfolioNavigation.to(context, Routes.contactView),
          text: ksGetInTouch,
          defaultBorderColor: kSage,
          defaultBoxShadowColor: kSage,
          defaultTextColor: kSage,
          hoverBackgroundColor: kSage,
          hoverTextColor: kGround,
        ),
      ],
    );
  }
}
