import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/app/app.dart';
import 'package:personal_portfolio/model/experience_model.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';
import 'package:personal_portfolio/ui/widgets/content_container.dart';
import 'package:personal_portfolio/ui/widgets/custom_button.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_navigation.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_panel.dart';

/// Responsive Experience timeline body. Rendered inside the shared [Wrapper]
/// chrome, so it offsets its content for the transparent app bar and scrolls.
class ExperienceContent extends StatefulWidget {
  const ExperienceContent({
    super.key,
    required this.experiences,
    this.isBusy = false,
    this.errorMessage,
    this.onRetry,
  });

  final List<ExperienceEntry> experiences;
  final bool isBusy;
  final String? errorMessage;
  final VoidCallback? onRetry;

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
          child: ContentContainer(
            padding: EdgeInsets.only(
              top: s120,
              bottom: isMobile ? s56 : s80,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionLabel(text: 'Career'),
                const SizedBox(height: s16),
                Semantics(
                  header: true,
                  child: AnimatedTextSlideBoxTransition(
                    controller: _headingController,
                    text: ksExperienceTitle,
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
                    ksExperienceIntro,
                    hyphens: Hyphens.hidden,
                    style: _bodyStyle(textTheme, isMobile)?.copyWith(
                      color: kInk,
                      fontSize: isMobile ? 15 : 17,
                      height: 1.7,
                    ),
                  ),
                ),
                const SizedBox(height: s56),
                if (widget.isBusy)
                  const _StatusPanel(
                    icon: Icons.hourglass_top_rounded,
                    title: ksLoadingExperience,
                    showProgress: true,
                  )
                else if (widget.errorMessage != null)
                  _StatusPanel(
                    icon: Icons.error_outline_rounded,
                    title: ksExperienceErrorTitle,
                    message: widget.errorMessage!,
                    actionLabel: ksRetry,
                    onAction: widget.onRetry,
                  )
                else if (widget.experiences.isEmpty)
                  const _StatusPanel(
                    icon: Icons.terminal_rounded,
                    title: ksNoExperience,
                    message: ksNoExperienceBody,
                  )
                else
                  for (int index = 0;
                      index < widget.experiences.length;
                      index++)
                    _buildEntry(
                      widget.experiences[index],
                      isLast: index == widget.experiences.length - 1,
                      isMobile: isMobile,
                      isDesktop: isDesktop,
                      textTheme: textTheme,
                    ),
                // The CTA stays visible in every state so a failed or empty
                // timeline still offers a way forward.
                const SizedBox(height: s16),
                _buildCta(textTheme, isMobile, isDesktop),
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

  static final BoxDecoration _dotDecoration = BoxDecoration(
    shape: BoxShape.circle,
    color: kGold,
    border: Border.all(color: kGround, width: 2),
    boxShadow: <BoxShadow>[
      BoxShadow(color: kGold.withValues(alpha: 0.22), blurRadius: 10),
    ],
  );

  Widget _buildEntry(
    ExperienceEntry entry, {
    required bool isLast,
    required bool isMobile,
    required bool isDesktop,
    required TextTheme textTheme,
  }) {
    final double railWidth = isDesktop ? s40 : s24;
    final double periodWidth = isDesktop ? s120 + s12 : s0;
    final double dotSize = isDesktop ? s14 : s12;
    final double bottomGap = isLast ? s0 : (isMobile ? s20 : s28);

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        if (!isLast)
          Positioned(
            left: periodWidth + railWidth / 2 - 0.5,
            top: dotSize,
            bottom: 0,
            child: SizedBox(
              width: 1,
              child: ColoredBox(color: kBorder),
            ),
          ),
        Padding(
          padding: EdgeInsets.only(bottom: bottomGap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (isDesktop)
                SizedBox(
                  width: periodWidth,
                  child: Padding(
                    padding: const EdgeInsets.only(top: s2, right: s16),
                    child: _buildPeriod(entry, textTheme),
                  ),
                ),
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
              SizedBox(width: isDesktop ? s20 : s8),
              Expanded(
                child: _buildEntryCard(
                  entry,
                  showPeriod: !isDesktop,
                  isMobile: isMobile,
                  textTheme: textTheme,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPeriod(ExperienceEntry entry, TextTheme textTheme) {
    return Text(
      entry.period.toUpperCase(),
      style: textTheme.bodySmall?.copyWith(
        color: kGold,
        fontFamily: 'JetBrainsMono',
        letterSpacing: 1.8,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
    );
  }

  Widget _buildEntryCard(
    ExperienceEntry entry, {
    required bool showPeriod,
    required bool isMobile,
    required TextTheme textTheme,
  }) {
    return PortfolioPanel(
      padding: EdgeInsets.all(isMobile ? s20 : s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (showPeriod) ...<Widget>[
            Row(
              children: <Widget>[
                Container(width: s16, height: s2, color: kGold),
                const SizedBox(width: s8),
                Expanded(child: _buildPeriod(entry, textTheme)),
              ],
            ),
            const SizedBox(height: s12),
          ],
          Text(
            entry.role,
            style: (isMobile ? textTheme.titleMedium : textTheme.headlineSmall)
                ?.copyWith(
              color: kInk,
              height: 1.28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: s6),
          Text(
            entry.organization,
            style: textTheme.bodyMedium?.copyWith(
              color: kSage,
              fontFamily: 'JetBrainsMono',
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: s16),
          Text(
            entry.summary,
            hyphens: Hyphens.hidden,
            style: _bodyStyle(textTheme, isMobile),
          ),
          if (entry.highlights.isNotEmpty) ...<Widget>[
            const SizedBox(height: s16),
            for (final String highlight in entry.highlights)
              _buildHighlight(highlight, textTheme, isMobile),
          ],
          if (entry.tags.isNotEmpty) ...<Widget>[
            const SizedBox(height: s18),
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
              width: s5,
              height: s5,
              decoration: BoxDecoration(
                color: kGold,
                borderRadius: BorderRadius.circular(1),
              ),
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
      padding: const EdgeInsets.symmetric(horizontal: s10, vertical: s6),
      decoration: BoxDecoration(
        color: kSage.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(4),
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

  Widget _buildCta(
    TextTheme textTheme,
    bool isMobile,
    bool isDesktop,
  ) {
    final Widget copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionLabel(text: ksExperienceNextLabel),
        const SizedBox(height: s10),
        Text(
          ksExperienceCtaTitle,
          style: textTheme.titleMedium?.copyWith(
            color: kInk,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
        ),
        const SizedBox(height: s8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            ksExperienceCtaBody,
            hyphens: Hyphens.hidden,
            style: _bodyStyle(textTheme, isMobile),
          ),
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
}

/// Inline loading, empty and error panel for the timeline body.
class _StatusPanel extends StatelessWidget {
  const _StatusPanel({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.showProgress = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(s24),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, color: kGold, size: 20),
                const SizedBox(width: s10),
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.bodyLarge!.copyWith(
                      color: kInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (message != null) ...<Widget>[
              const SizedBox(height: s10),
              Text(
                message!,
                style: textTheme.bodyMedium!.copyWith(
                  color: kInkMuted,
                  height: 1.6,
                ),
              ),
            ],
            if (showProgress) ...<Widget>[
              const SizedBox(height: s16),
              SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  minHeight: 2,
                  color: kGold,
                  backgroundColor: kBlack26,
                  semanticsLabel: title,
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: s16),
              InkWell(
                onTap: onAction,
                borderRadius: BorderRadius.circular(4),
                mouseCursor: SystemMouseCursors.click,
                focusColor: kGold.withValues(alpha: 0.14),
                child: Container(
                  constraints: const BoxConstraints(minHeight: s44),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: s16,
                    vertical: s10,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: kGold),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    actionLabel!,
                    style: textTheme.bodySmall?.copyWith(
                      color: kGold,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
