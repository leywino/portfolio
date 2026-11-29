import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/app/app.dart';
import 'package:personal_portfolio/extensions/context_ex.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:personal_portfolio/ui/views/home/home_viewmodel.dart';
import 'package:personal_portfolio/ui/views/home/widgets/intro_job.dart';
import 'package:personal_portfolio/ui/views/home/widgets/intro_name.dart';
import 'package:personal_portfolio/ui/views/home/widgets/intro_socials.dart';
import 'package:personal_portfolio/ui/views/home/widgets/intro_tools.dart';
import 'package:personal_portfolio/ui/widgets/content_container.dart';
import 'package:personal_portfolio/ui/widgets/custom_button.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_navigation.dart';

class IntroSection extends StatefulWidget {
  const IntroSection({
    super.key,
    required this.viewModel,
  });

  final HomeViewModel viewModel;

  @override
  State<IntroSection> createState() => _IntroSectionState();
}

class _IntroSectionState extends State<IntroSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion && _animationController.value < 1) {
      _animationController.value = 1;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DeviceScreenType deviceType =
        getDeviceType(MediaQuery.sizeOf(context));
    final bool isMobile = deviceType == DeviceScreenType.mobile;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return ContentContainer(
      padding: EdgeInsets.only(
        top: isMobile ? s96 : s120,
        bottom: s48,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _reveal(
            begin: 0,
            end: 0.22,
            rise: s10,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(width: s24, height: s1, color: kGold),
                const SizedBox(width: s10),
                Flexible(
                  child: Text(
                    ksHiMyNameIs,
                    style: textTheme.bodySmall!.copyWith(
                      color: kInkMuted,
                      letterSpacing: 2.4,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: s14),
          IntroName(animationController: _animationController),
          const SizedBox(height: s18),
          _reveal(
            begin: 0.3,
            end: 0.5,
            child: const IntroJob(),
          ),
          const SizedBox(height: s20),
          _reveal(
            begin: 0.36,
            end: 0.6,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Text(
                ksHeroIntro,
                style: textTheme.bodyLarge!.copyWith(
                  color: kInkMuted,
                  height: 1.75,
                ),
              ),
            ),
          ),
          const SizedBox(height: s32),
          _reveal(
            begin: 0.46,
            end: 0.7,
            child: Wrap(
              spacing: s20,
              runSpacing: s16,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                CustomButton(
                  onTap: () =>
                      PortfolioNavigation.to(context, Routes.projectsView),
                  text: ksViewProjects,
                ),
                _HeroLink(
                  label: ksExperienceTitle,
                  onTap: () =>
                      PortfolioNavigation.to(context, Routes.experienceView),
                ),
                _HeroLink(
                  label: ksGetInTouch,
                  onTap: () =>
                      PortfolioNavigation.to(context, Routes.contactView),
                ),
              ],
            ),
          ),
          const SizedBox(height: s44),
          _reveal(
            begin: 0.56,
            end: 0.82,
            child: _buildSocialsAndTools(isMobile),
          ),
          const SizedBox(height: s40),
          _reveal(
            begin: 0.68,
            end: 0.95,
            child: _CapabilityStrip(compact: isMobile),
          ),
        ],
      ),
    );
  }

  /// Staggers a hero block onto the shared hero timeline.
  Widget _reveal({
    required double begin,
    required double end,
    required Widget child,
    double rise = s18,
  }) {
    return _HeroReveal(
      controller: _animationController,
      begin: begin,
      end: end,
      rise: rise,
      child: child,
    );
  }

  Widget _buildSocialsAndTools(bool isMobile) {
    return isMobile
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              IntroSocials(animationController: _animationController),
              const SizedBox(height: s18),
              const IntroTools(),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Flexible(
                child: IntroSocials(
                  animationController: _animationController,
                ),
              ),
              Container(
                width: s1,
                height: s20,
                margin: const EdgeInsets.symmetric(horizontal: s24),
                color: kBorder,
              ),
              const Flexible(child: IntroTools()),
            ],
          );
  }
}

/// Fades and lifts [child] along the hero controller's timeline.
class _HeroReveal extends StatelessWidget {
  const _HeroReveal({
    required this.controller,
    required this.begin,
    required this.end,
    required this.child,
    this.rise = s18,
  });

  final AnimationController controller;
  final double begin;
  final double end;
  final double rise;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return child;
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (BuildContext context, Widget? child) {
        final double t = Interval(
          begin,
          end,
          curve: Curves.easeOutCubic,
        ).transform(controller.value);
        if (t >= 1) return child!;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, rise * (1 - t)),
            child: child,
          ),
        );
      },
    );
  }
}

class _HeroLink extends StatefulWidget {
  const _HeroLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_HeroLink> createState() => _HeroLinkState();
}

class _HeroLinkState extends State<_HeroLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final Color color = _hovered ? kGold : kInkMuted;

    return Semantics(
      button: true,
      label: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(s4),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: s44),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: s4,
                vertical: s10,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      widget.label,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  const SizedBox(width: s8),
                  AnimatedSlide(
                    offset: _hovered ? const Offset(0.18, 0) : Offset.zero,
                    duration:
                        context.reduceMotion ? Duration.zero : durationHover,
                    curve: kStandardCurve,
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: s16,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CapabilityStrip extends StatelessWidget {
  const _CapabilityStrip({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Widget capabilities = Wrap(
      spacing: s20,
      runSpacing: s10,
      children: <Widget>[
        for (final String capability in ksCapabilities)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: s4,
                height: s4,
                decoration: BoxDecoration(
                  color: kSage,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: s8),
              Flexible(
                child: Text(
                  capability,
                  style: textTheme.bodySmall!.copyWith(
                    color: kInkMuted,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: s20),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: kBorder)),
      ),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  ksFocusLabel.toUpperCase(),
                  style: textTheme.bodySmall!.copyWith(
                    color: kGold,
                    letterSpacing: 2.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: s12),
                capabilities,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: s96,
                  child: Text(
                    ksFocusLabel.toUpperCase(),
                    style: textTheme.bodySmall!.copyWith(
                      color: kGold,
                      letterSpacing: 2.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(child: capabilities),
              ],
            ),
    );
  }
}
