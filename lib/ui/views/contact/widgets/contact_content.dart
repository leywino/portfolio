import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/model/social_media.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:personal_portfolio/ui/views/contact/contact_viewmodel.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';
import 'package:personal_portfolio/ui/widgets/content_container.dart';
import 'package:personal_portfolio/ui/widgets/custom_button.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_panel.dart';
import 'package:personal_portfolio/ui/widgets/reveal_on_scroll.dart';

/// Responsive Contact page body. Rendered inside the shared [Wrapper] chrome,
/// so it offsets its content for the transparent app bar and scrolls.
class ContactContent extends StatefulWidget {
  const ContactContent({super.key, required this.viewModel});

  final ContactViewModel viewModel;

  @override
  State<ContactContent> createState() => _ContactContentState();
}

class _ContactContentState extends State<ContactContent>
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
      backgroundColor: kGround,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ContentContainer(
            padding: const EdgeInsets.only(top: s120, bottom: s56),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionLabel(text: 'Contact'),
                const SizedBox(height: s16),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    return Semantics(
                      header: true,
                      child: AnimatedTextSlideBoxTransition(
                        controller: _headingController,
                        text: ksWorkingTogether,
                        boxColor: kGold,
                        coverColor: kGround,
                        textStyle: (isDesktop
                                ? textTheme.displaySmall
                                : textTheme.headlineMedium)
                            ?.copyWith(color: kInk),
                        maxLines: 2,
                        width: constraints.maxWidth,
                      ),
                    );
                  },
                ),
                const SizedBox(height: s20),
                _AvailabilityRow(textTheme: textTheme),
                const SizedBox(height: s16),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Text(
                    ksContactSupporting,
                    hyphens: Hyphens.hidden,
                    style:
                        (isMobile ? textTheme.bodyMedium : textTheme.bodyLarge)
                            ?.copyWith(color: kInkMuted, height: 1.8),
                  ),
                ),
                const SizedBox(height: s40),
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        flex: 5,
                        child: RevealOnScroll(
                          child: _buildDetailsCard(isMobile),
                        ),
                      ),
                      const SizedBox(width: s24),
                      Expanded(
                        flex: 4,
                        child: RevealOnScroll(
                          delay: const Duration(milliseconds: 70),
                          child: _buildSocialsCard(textTheme),
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      RevealOnScroll(child: _buildDetailsCard(isMobile)),
                      const SizedBox(height: s20),
                      RevealOnScroll(
                        delay: const Duration(milliseconds: 70),
                        child: _buildSocialsCard(textTheme),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailsCard(bool compact) {
    return PortfolioPanel(
      accent: kGold,
      padding: EdgeInsets.all(compact ? s20 : s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionLabel(text: ksContactInfo),
          const SizedBox(height: s20),
          _buildContactRow(
            icon: Icons.mail_outline,
            label: 'Email',
            value: ksEmail,
            successMessage: ksEmailCopied,
            compact: compact,
          ),
          const SizedBox(height: s12),
          _buildContactRow(
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: ksPhone,
            successMessage: ksPhoneCopied,
            compact: compact,
          ),
          const SizedBox(height: s24),
          CustomButton(
            onTap: ksEmail.launchEmail,
            text: ksEmailMe,
          ),
        ],
      ),
    );
  }

  Widget _buildSocialsCard(TextTheme textTheme) {
    return PortfolioPanel(
      accent: kSage,
      padding: const EdgeInsets.all(s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionLabel(text: ksFindMeOnline, color: kSage),
          const SizedBox(height: s20),
          Wrap(
            spacing: s8,
            runSpacing: s8,
            children: <Widget>[
              for (final SocialMedia media in ksSocialMedia)
                _SocialLink(media: media),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow({
    required IconData icon,
    required String label,
    required String value,
    required String successMessage,
    required bool compact,
  }) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool copied = widget.viewModel.isCopied(value);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          width: s40,
          height: s40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: kSurfaceElevated,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: kBorder),
          ),
          child: Icon(icon, color: kGold, size: s18),
        ),
        const SizedBox(width: s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label.toUpperCase(),
                style: textTheme.bodySmall?.copyWith(
                  color: kInkSubtle,
                  letterSpacing: 1.6,
                  fontSize: 10,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: s4),
              SelectableText(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  color: kInk,
                  fontSize: compact ? 11.5 : 13.5,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => _copyToClipboard(context, value, successMessage),
          icon: Icon(copied ? Icons.check : Icons.copy, size: s18),
          color: copied ? kSage : kInkMuted,
          hoverColor: kGold.withValues(alpha: 0.12),
          focusColor: kGold.withValues(alpha: 0.16),
          tooltip: copied ? ksCopied : 'Copy $label',
        ),
      ],
    );
  }

  Future<void> _copyToClipboard(
    BuildContext context,
    String value,
    String successMessage,
  ) async {
    final bool copied = await widget.viewModel.copyToClipboard(value);
    if (!context.mounted) return;

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          copied ? successMessage : ksCopyFailed,
          style: TextStyle(color: kInk),
        ),
        duration: duration2000,
        backgroundColor: kSurfaceElevated,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(s16),
      ),
    );
  }
}

class _AvailabilityRow extends StatelessWidget {
  const _AvailabilityRow({required this.textTheme});

  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: s8,
          height: s8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: kSage),
        ),
        const SizedBox(width: s8),
        Flexible(
          child: Text(
            ksOpenToWork.toUpperCase(),
            style: textTheme.bodySmall?.copyWith(
              color: kSage,
              letterSpacing: 1.6,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// Labelled external link. Icon-only buttons left the destinations ambiguous
/// and gave keyboard users no visible target name.
class _SocialLink extends StatefulWidget {
  const _SocialLink({required this.media});

  final SocialMedia media;

  @override
  State<_SocialLink> createState() => _SocialLinkState();
}

class _SocialLinkState extends State<_SocialLink> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bool active = _hovered || _focused;

    return Semantics(
      link: true,
      label: widget.media.label,
      child: Tooltip(
        message: widget.media.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.media.link.launchWebsite,
            onHover: (bool hovered) => setState(() => _hovered = hovered),
            onFocusChange: (bool focused) => setState(() => _focused = focused),
            borderRadius: BorderRadius.circular(6),
            mouseCursor: SystemMouseCursors.click,
            focusColor: kGold.withValues(alpha: 0.12),
            child: AnimatedContainer(
              duration: context.reduceMotion ? Duration.zero : durationHover,
              curve: kStandardCurve,
              constraints: const BoxConstraints(minHeight: s44),
              padding:
                  const EdgeInsets.symmetric(horizontal: s12, vertical: s8),
              decoration: BoxDecoration(
                color:
                    active ? kGold.withValues(alpha: 0.10) : kSurfaceElevated,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: active ? kGold : kBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  widget.media.icon,
                  const SizedBox(width: s8),
                  Flexible(
                    child: Text(
                      widget.media.label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: active ? kInk : kInkMuted,
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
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
