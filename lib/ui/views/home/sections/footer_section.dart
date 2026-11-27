import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/home/home_viewmodel.dart';
import 'package:personal_portfolio/ui/views/home/widgets/footer_contact.dart';
import 'package:personal_portfolio/ui/views/home/widgets/footer_credits.dart';
import 'package:personal_portfolio/ui/views/home/widgets/footer_cta.dart';
import 'package:personal_portfolio/ui/views/home/widgets/footer_signature.dart';
import 'package:personal_portfolio/ui/widgets/custom_slider.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:visibility_detector/visibility_detector.dart';

class FooterSection extends StatefulWidget {
  const FooterSection({super.key, required HomeViewModel viewModel})
      : _viewModel = viewModel;

  final HomeViewModel _viewModel;

  @override
  State<FooterSection> createState() => _FooterSectionState();
}

class _FooterSectionState extends State<FooterSection>
    with TickerProviderStateMixin {
  late AnimationController _sliderController;
  late AnimationController _textController;
  final List<Interval> _sliderIntervals = [];
  double _footerHeight = 250;
  Size? _lastSize;
  bool _isDisposed = false;
  bool _hasStartedAnimation = false;
  bool _reduceMotion = false;

  static final TextStyle _footerTextStyle = TextStyle(
    color: kInkMuted,
    fontFamily: 'JetBrainsMono',
    fontFamilyFallback: const <String>['NotoSans', 'NotoColorEmoji'],
  );

  @override
  void initState() {
    super.initState();
    _sliderController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    for (int i = 0; i < 5; i++) {
      final start = Duration(milliseconds: 100 * i);
      final end = start + const Duration(milliseconds: 800);
      _sliderIntervals.add(
        Interval(
          start.inMilliseconds / 2000,
          end.inMilliseconds / 2000,
        ),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Size size = MediaQuery.sizeOf(context);
    if (_lastSize != size) {
      _lastSize = size;
      final DeviceScreenType deviceType = getDeviceType(size);
      if (deviceType == DeviceScreenType.tablet) {
        _footerHeight = size.height * 0.3;
      } else if (deviceType == DeviceScreenType.mobile) {
        _footerHeight = 470;
      } else {
        _footerHeight = 250;
      }
    }

    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_reduceMotion) {
      _revealInstantly();
    }
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _textController.dispose();
    _sliderController.dispose();
    super.dispose();
  }

  void _startAnimation() async {
    if (_isDisposed || _hasStartedAnimation) return;
    _hasStartedAnimation = true;
    if (_reduceMotion) {
      _revealInstantly();
      return;
    }
    _sliderController.forward();
    await Future<void>.delayed(duration1000);
    if (_isDisposed || !mounted) return;
    _textController.forward();
  }

  /// Reduced motion: show the finished footer immediately without running the
  /// sweeping sliders or the text reveal.
  void _revealInstantly() {
    _hasStartedAnimation = true;
    if (_sliderController.value < 1) _sliderController.value = 1;
    if (_textController.value < 1) _textController.value = 1;
  }

  void _scrollToUp() {
    final ScrollController? controller = widget._viewModel.scrollController;
    if (controller == null || !controller.hasClients) return;
    if (_reduceMotion) {
      controller.jumpTo(0);
      return;
    }
    controller.animateTo(
      0,
      duration: duration500,
      curve: Curves.easeInOut,
    );
  }

  Widget _buildMobileLayout(DeviceScreenType deviceType) {
    return <Widget>[
      verticalSpaceLarge,
      _buildFooterCTA(deviceType),
      verticalSpaceLarge,
      const FooterContact(),
      // const FooterCredits(), // You can enable if needed
      verticalSpaceLarge,
      _buildFooterSignature(),
    ].addColumn(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
    );
  }

  Widget _buildTabletNarrowLayout(DeviceScreenType deviceType) {
    return Stack(
      alignment: Alignment.centerLeft,
      children: [
        _buildMainRow(deviceType),
        _buildFooterSignature()
            .addPadding(edgeInsets: const EdgeInsets.only(left: s16)),
      ],
    );
  }

  Widget _buildDesktopLayout(DeviceScreenType deviceType) {
    return Stack(
      alignment: Alignment.center,
      children: [
        _buildMainRow(deviceType),
        _buildFooterSignature(),
      ],
    );
  }

  Widget _buildMainRow(DeviceScreenType deviceType) {
    // Wrap instead of Row so the CTA and contact block stack on narrow
    // tablet widths rather than overflowing horizontally.
    return <Widget>[
      _buildFooterCTA(deviceType),
      _buildFooterContact(),
    ].addWrap(
      spacing: s16,
      vSpacing: s16,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.start,
    );
  }

  Widget _buildFooterContact() {
    return <Widget>[
      const FooterContact(),
      const FooterCredits(),
    ]
        .addColumn(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.start,
        )
        .addPadding(edgeInsets: const EdgeInsets.only(right: s16));
  }

  Widget _buildFooterCTA(DeviceScreenType deviceType) {
    return FooterCTA(
      deviceType: deviceType,
      textController: _textController,
    );
  }

  Widget _buildFooterSignature() {
    return FooterSignature(
      scrollToUp: _scrollToUp,
      textController: _textController,
    );
  }

  Widget _buildChildren(DeviceScreenType deviceType) {
    final isMobile = deviceType == DeviceScreenType.mobile;
    final isTablet = deviceType == DeviceScreenType.tablet;

    if (isMobile) {
      return _buildMobileLayout(deviceType);
    } else if (isTablet && screenWidth(context) < 760) {
      return _buildTabletNarrowLayout(deviceType);
    } else {
      return _buildDesktopLayout(deviceType);
    }
  }

  @override
  Widget build(BuildContext context) {
    final DeviceScreenType currentDeviceType =
        getDeviceType(MediaQuery.sizeOf(context));

    return VisibilityDetector(
      key: const ValueKey("footer_section"),
      onVisibilityChanged: (VisibilityInfo info) {
        if (!mounted || _isDisposed) return;
        // One-shot: VisibilityDetector reports partial fractions while the
        // footer scrolls in and out, and the old "reset below 50%" branch
        // replayed the entire wipe every time the user scrolled back up.
        if (info.visibleFraction > 0.5) {
          _startAnimation();
        }
      },
      child: DefaultTextStyle(
        style: _footerTextStyle,
        child: <Widget>[
          ...List<Widget>.generate(
            5,
            (int index) => CustomSlider(
              width: screenWidth(context),
              height: _footerHeight,
              animation: _sliderController,
              interval: _sliderIntervals[index],
              color: kSurfaceElevated,
              isForward: true,
            ),
          ),
          _buildChildren(currentDeviceType)
              .addPadding(
                edgeInsets: EdgeInsets.symmetric(
                  horizontal:
                      currentDeviceType == DeviceScreenType.mobile ? s0 : s32,
                  vertical:
                      currentDeviceType == DeviceScreenType.mobile ? s0 : s16,
                ),
              )
              .addSizedBox(width: screenWidth(context)),
        ].addStack(),
      ).addConstrainedBox(minHeight: _footerHeight).addContainer(
            width: screenWidth(context),
            decoration: BoxDecoration(
              color: kSurface,
              border: Border(top: BorderSide(color: kBorder)),
            ),
          ),
    );
  }
}
