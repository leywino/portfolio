import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/model/social_media.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/contact/contact_viewmodel.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';
import 'package:personal_portfolio/ui/widgets/custom_button.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_panel.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';

/// Responsive Contact page body. Rendered inside the shared [Wrapper] chrome,
/// so it offsets its content for the transparent app bar and scrolls.
class ContactContent extends StatefulWidget {
  const ContactContent({
    super.key,
    required this.viewModel,
    required this.horizontalPadding,
    required this.topPadding,
  });

  final ContactViewModel viewModel;
  final double horizontalPadding;
  final double topPadding;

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
  Widget build(BuildContext context) {
    final DeviceScreenType deviceType =
        getDeviceType(MediaQuery.sizeOf(context));
    final bool isDesktop = deviceType == DeviceScreenType.desktop;
    final bool isMobile = deviceType == DeviceScreenType.mobile;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Widget details = _buildDetailsCard(textTheme, isMobile);
    final Widget socials = _buildSocialsCard(textTheme, isMobile);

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
                    const SectionLabel(text: 'Contact'),
                    verticalSpaceSmall,
                    AnimatedTextSlideBoxTransition(
                      controller: _headingController,
                      text: ksContactTitle,
                      boxColor: kGold,
                      coverColor: kGround,
                      textStyle: (isDesktop
                              ? textTheme.titleLarge
                              : textTheme.titleSmall)
                          ?.copyWith(color: kInk, letterSpacing: -0.5),
                    ),
                    verticalSpaceMedium,
                    Text(
                      ksWorkingTogether,
                      style: (isMobile
                              ? textTheme.bodyLarge
                              : textTheme.labelLarge)
                          ?.copyWith(
                        color: kInk,
                        fontFamily: 'JetBrainsMono',
                        height: 1.3,
                      ),
                    ),
                    verticalSpaceSmall,
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: s8,
                          height: s8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: kSage,
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: kSage.withValues(alpha: 0.35),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: s8),
                        Flexible(
                          child: Text(
                            ksOpenToWork.toUpperCase(),
                            style: textTheme.bodySmall?.copyWith(
                              color: kSage,
                              fontFamily: 'JetBrainsMono',
                              letterSpacing: 1.6,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    verticalSpaceSmall,
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: Text(
                        ksContactSupporting,
                        hyphens: Hyphens.hidden,
                        style: _bodyStyle(textTheme, isMobile)?.copyWith(
                          color: kInkMuted,
                          fontSize: isMobile ? 14 : 16,
                        ),
                      ),
                    ),
                    verticalSpaceMassive,
                    if (isDesktop)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(flex: 5, child: details),
                          const SizedBox(width: s32),
                          Expanded(flex: 4, child: socials),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          details,
                          verticalSpaceLarge,
                          socials,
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

  Widget _buildDetailsCard(TextTheme textTheme, bool isMobile) {
    return PortfolioPanel(
      accent: kGold,
      padding: EdgeInsets.all(isMobile ? s16 : s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionLabel(text: ksContactInfo),
          verticalSpaceMedium,
          _buildContactRow(
            context,
            icon: Icons.mail_outline,
            label: 'Email',
            value: ksEmail,
            successMessage: ksEmailCopied,
            textTheme: textTheme,
            compact: isMobile,
          ),
          verticalSpaceSmall,
          CustomButton(
            onTap: ksEmail.launchEmail,
            text: ksEmailMe,
          ),
          Divider(color: kBorder, height: s32),
          _buildContactRow(
            context,
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: ksPhone,
            successMessage: ksPhoneCopied,
            textTheme: textTheme,
            compact: isMobile,
          ),
        ],
      ),
    );
  }

  Widget _buildSocialsCard(TextTheme textTheme, bool isMobile) {
    return PortfolioPanel(
      accent: kSage,
      padding: EdgeInsets.all(isMobile ? s16 : s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionLabel(text: ksFindMeOnline, color: kSage),
          verticalSpaceMedium,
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

  Widget _buildContactRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required String successMessage,
    required TextTheme textTheme,
    required bool compact,
  }) {
    final bool copied = widget.viewModel.isCopied(value);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          width: s36,
          height: s36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: kSurfaceElevated,
            borderRadius: BorderRadius.circular(6),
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
                  fontFamily: 'JetBrainsMono',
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
                  fontFamily: 'JetBrainsMono',
                  fontSize: compact ? 12.5 : 13.5,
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
          tooltip: copied ? ksCopied : ksCopy,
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
          style: TextStyle(
            color: kInk,
            fontFamily: 'JetBrainsMono',
          ),
        ),
        duration: duration2000,
        backgroundColor: kSurfaceElevated,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(s16),
      ),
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
        child: InkWell(
          onTap: widget.media.link.launchWebsite,
          onHover: (bool hovered) => setState(() => _hovered = hovered),
          onFocusChange: (bool focused) => setState(() => _focused = focused),
          borderRadius: BorderRadius.circular(6),
          mouseCursor: SystemMouseCursors.click,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: s44),
            padding: const EdgeInsets.symmetric(horizontal: s12, vertical: s8),
            decoration: BoxDecoration(
              color: active ? kGold.withValues(alpha: 0.10) : kSurfaceElevated,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: active ? kGold : kBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                widget.media.icon,
                const SizedBox(width: s8),
                // Wrap labels shrink instead of overflowing their pill at
                // large accessibility text scales.
                Flexible(
                  child: Text(
                    widget.media.label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: active ? kInk : kInkMuted,
                          fontFamily: 'JetBrainsMono',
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
    );
  }
}
