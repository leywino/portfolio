import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:personal_portfolio/ui/views/home/home_viewmodel.dart';
import 'package:personal_portfolio/ui/views/home/widgets/footer_contact.dart';
import 'package:personal_portfolio/ui/views/home/widgets/footer_credits.dart';
import 'package:personal_portfolio/ui/views/home/widgets/footer_cta.dart';
import 'package:personal_portfolio/ui/views/home/widgets/footer_signature.dart';
import 'package:personal_portfolio/ui/widgets/content_container.dart';
import 'package:personal_portfolio/ui/widgets/custom_slider.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Closing section of the long-form pages.
///
/// The wipe is decorative and deliberately confined to a hairline at the top
/// of the surface; the old version painted five full-height bars behind the
/// contact copy, which made the text flicker through the reveal.
class FooterSection extends StatefulWidget {
  const FooterSection({super.key, required HomeViewModel viewModel})
      : _viewModel = viewModel;

  final HomeViewModel _viewModel;

  @override
  State<FooterSection> createState() => _FooterSectionState();
}

class _FooterSectionState extends State<FooterSection>
    with TickerProviderStateMixin {
  static const List<Interval> _wipeIntervals = <Interval>[
    Interval(0, 0.4),
    Interval(0.05, 0.45),
    Interval(0.1, 0.5),
    Interval(0.15, 0.55),
    Interval(0.2, 0.6),
  ];

  late final AnimationController _sliderController;
  late final AnimationController _textController;
  bool _isDisposed = false;
  bool _hasStartedAnimation = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _sliderController = AnimationController(
      duration: duration2000,
      vsync: this,
    );
    _textController = AnimationController(
      duration: duration1000,
      vsync: this,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = context.reduceMotion;
    if (_reduceMotion) _revealInstantly();
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _textController.dispose();
    _sliderController.dispose();
    super.dispose();
  }

  void _startAnimation() {
    if (_isDisposed || _hasStartedAnimation) return;
    _hasStartedAnimation = true;
    if (_reduceMotion) {
      _revealInstantly();
      return;
    }
    // Both run from the same visibility event. There is no artificial delay
    // between the wipe and the text; the text reveal is short enough to feel
    // part of the same movement.
    _sliderController.forward();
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

  @override
  Widget build(BuildContext context) {
    final bool isMobile =
        getDeviceType(MediaQuery.sizeOf(context)) == DeviceScreenType.mobile;

    return VisibilityDetector(
      key: const ValueKey('footer_section'),
      onVisibilityChanged: (VisibilityInfo info) {
        if (!mounted || _isDisposed) return;
        // One-shot: scrolling back up must never replay the reveal.
        if (info.visibleFraction > 0.2) _startAnimation();
      },
      child: RepaintBoundary(
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: kSurface,
            border: Border(top: BorderSide(color: kBorder)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _buildWipe(),
              ContentContainer(
                padding: EdgeInsets.only(
                  top: isMobile ? s40 : s48,
                  bottom: s24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (isMobile) ...<Widget>[
                      _buildFooterCTA(isMobile),
                      const SizedBox(height: s32),
                      const FooterContact(),
                    ] else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(flex: 5, child: _buildFooterCTA(false)),
                          const SizedBox(width: s48),
                          const Expanded(flex: 4, child: FooterContact()),
                        ],
                      ),
                    const SizedBox(height: s32),
                    Divider(color: kBorder, height: s1),
                    const SizedBox(height: s20),
                    if (isMobile)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const FooterCredits(),
                          const SizedBox(height: s16),
                          _buildFooterSignature(false),
                        ],
                      )
                    else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Expanded(child: FooterCredits()),
                          const SizedBox(width: s24),
                          _buildFooterSignature(true),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWipe() {
    return RepaintBoundary(
      child: IgnorePointer(
        child: SizedBox(
          height: s2,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: ColoredBox(color: kBorder),
                  ),
                  for (final Interval interval in _wipeIntervals)
                    CustomSlider(
                      width: constraints.maxWidth,
                      height: s2,
                      animation: _sliderController,
                      interval: interval,
                      color: Color.alphaBlend(
                        kGold.withValues(alpha: 0.55),
                        kSurfaceElevated,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFooterCTA(bool isMobile) {
    return FooterCTA(
      deviceType: isMobile ? DeviceScreenType.mobile : DeviceScreenType.desktop,
      textController: _textController,
    );
  }

  Widget _buildFooterSignature(bool alignEnd) {
    return FooterSignature(
      scrollToUp: _scrollToUp,
      alignEnd: alignEnd,
    );
  }
}
