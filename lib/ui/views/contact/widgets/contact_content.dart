import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/model/social_media.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/contact/contact_viewmodel.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';
import 'package:personal_portfolio/ui/widgets/custom_button.dart';
import 'package:responsive_builder/responsive_builder.dart';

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
                    AnimatedTextSlideBoxTransition(
                      controller: _headingController,
                      text: ksContactTitle,
                      boxColor: kWhite,
                      coverColor: kPrimary,
                      textStyle: (isDesktop
                              ? textTheme.titleLarge
                              : textTheme.titleSmall)
                          ?.copyWith(color: kWhite),
                    ),
                    verticalSpaceMedium,
                    Text(
                      ksWorkingTogether,
                      style: (isMobile
                              ? textTheme.bodyLarge
                              : textTheme.labelLarge)
                          ?.copyWith(
                        color: kWhite,
                        fontFamily: 'JetBrainsMono',
                      ),
                    ),
                    verticalSpaceSmall,
                    Text(
                      ksOpenToWork,
                      style: textTheme.bodyLarge?.copyWith(
                        color: kCoralPink,
                        fontFamily: 'JetBrainsMono',
                      ),
                    ),
                    verticalSpaceSmall,
                    Text(
                      ksContactSupporting,
                      hyphens: Hyphens.hidden,
                      // On the page background, so use the higher-contrast body
                      // color instead of the muted card text color.
                      style: _bodyStyle(textTheme, isMobile)?.copyWith(
                        color: kWhite,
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

  Widget _buildDetailsCard(TextTheme textTheme, bool isMobile) {
    return _buildCard(
      isMobile: isMobile,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildSectionTitle(textTheme, ksContactInfo, isMobile: isMobile),
          verticalSpaceMedium,
          _buildContactRow(
            context,
            icon: Icons.mail_outline,
            value: ksEmail,
            successMessage: ksEmailCopied,
            textTheme: textTheme,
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
            value: ksPhone,
            successMessage: ksPhoneCopied,
            textTheme: textTheme,
          ),
        ],
      ),
    );
  }

  Widget _buildSocialsCard(TextTheme textTheme, bool isMobile) {
    return _buildCard(
      isMobile: isMobile,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildSectionTitle(textTheme, ksFindMeOnline, isMobile: isMobile),
          verticalSpaceMedium,
          Wrap(
            spacing: s12,
            runSpacing: s12,
            children: <Widget>[
              for (final SocialMedia media in ksSocialMedia)
                _buildSocialButton(media),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String successMessage,
    required TextTheme textTheme,
  }) {
    final bool copied = widget.viewModel.isCopied(value);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: s2),
          child: Icon(icon, color: kCoralPink, size: s18),
        ),
        horizontalSpaceSmall,
        Expanded(
          child: SelectableText(
            value,
            style: textTheme.bodyMedium?.copyWith(
              color: kLightGray,
              fontFamily: 'JetBrainsMono',
            ),
          ),
        ),
        IconButton(
          onPressed: () => _copyToClipboard(context, value, successMessage),
          icon: Icon(copied ? Icons.check : Icons.copy, size: s18),
          color: copied ? kSecondary : kLightGray,
          tooltip: copied ? ksCopied : ksCopy,
        ),
      ],
    );
  }

  Widget _buildSocialButton(SocialMedia media) {
    return IconButton(
      onPressed: media.link.launchWebsite,
      icon: media.icon,
      tooltip: media.label,
      style: IconButton.styleFrom(
        backgroundColor: kPrimary,
        hoverColor: kCoralPink.withValues(alpha: 0.2),
        side: BorderSide(color: kSecondary),
        shape: const RoundedRectangleBorder(),
      ),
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
            color: kWhite,
            fontFamily: 'JetBrainsMono',
          ),
        ),
        duration: duration2000,
        backgroundColor: kDarkSlate,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(s16),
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
