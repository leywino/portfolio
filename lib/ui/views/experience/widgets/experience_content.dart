import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/app/app.dart';
import 'package:personal_portfolio/model/experience_model.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';
import 'package:personal_portfolio/ui/widgets/custom_button.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_navigation.dart';
import 'package:responsive_builder/responsive_builder.dart';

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
                    AnimatedTextSlideBoxTransition(
                      controller: _headingController,
                      text: ksExperienceTitle,
                      boxColor: kWhite,
                      coverColor: kPrimary,
                      textStyle: (isDesktop
                              ? textTheme.titleLarge
                              : textTheme.titleSmall)
                          ?.copyWith(color: kWhite),
                    ),
                    verticalSpaceMedium,
                    Text(
                      ksExperienceIntro,
                      hyphens: Hyphens.hidden,
                      style: _bodyStyle(textTheme, isMobile)?.copyWith(
                        color: kWhite,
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
      color: kLightGray,
      fontFamily: 'JetBrainsMono',
      height: 1.8,
    );
  }

  Widget _buildEntry(
    ExperienceEntry entry, {
    required bool isLast,
    required bool isMobile,
  }) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final double railWidth = isMobile ? s20 : s40;
    final double dotSize = isMobile ? s12 : s16;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: railWidth,
            child: Column(
              children: <Widget>[
                Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: kCoralPink,
                    border: Border.all(color: kGround, width: 2),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: kGold.withValues(alpha: 0.25),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: s2, color: kBorder),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: isMobile ? s8 : s12,
                bottom: isLast ? s0 : (isMobile ? s24 : s32),
              ),
              child: _buildEntryCard(entry, textTheme, isMobile),
            ),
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
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? s16 : s24),
      decoration: BoxDecoration(
        color: kSurface,
        border: Border.all(color: kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            entry.period.toUpperCase(),
            style: textTheme.bodySmall?.copyWith(
              color: kCoralPink,
              fontFamily: 'JetBrainsMono',
              letterSpacing: 3,
            ),
          ),
          verticalSpaceSmall,
          Text(
            entry.role,
            style: (isMobile ? textTheme.bodyLarge : textTheme.labelLarge)
                ?.copyWith(
              color: kWhite,
              fontFamily: 'JetBrainsMono',
            ),
          ),
          verticalSpaceTiny,
          Text(
            entry.organization,
            style: textTheme.bodyMedium?.copyWith(
              color: kSecondary,
              fontFamily: 'JetBrainsMono',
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
              color: kCoralPink,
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
      padding: const EdgeInsets.symmetric(horizontal: s10, vertical: s4),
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

  Widget _buildCta() {
    return Wrap(
      spacing: s16,
      runSpacing: s16,
      children: <Widget>[
        CustomButton(
          onTap: () => PortfolioNavigation.to(context, Routes.projectsView),
          text: ksViewProjects,
          defaultBorderColor: kWhite,
          defaultBoxShadowColor: kWhite,
          defaultTextColor: kWhite,
          hoverBackgroundColor: kWhite,
          hoverTextColor: kPrimary,
        ),
        CustomButton(
          onTap: () => PortfolioNavigation.to(context, Routes.contactView),
          text: ksGetInTouch,
        ),
      ],
    );
  }
}
