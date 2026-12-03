import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/animated_slide_box.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:visibility_detector/visibility_detector.dart';

class PageHeader extends StatefulWidget {
  const PageHeader({
    super.key,
    required this.headingText,
  });

  final String headingText;

  @override
  State<PageHeader> createState() => _PageHeaderState();
}

class _PageHeaderState extends State<PageHeader> with TickerProviderStateMixin {
  late AnimationController _titleController;
  late AnimationController _stickController;
  bool _reduceMotion = false;
  bool _hasAppliedMotion = false;
  bool _isVisible = true;

  @override
  void initState() {
    super.initState();
    _titleController = AnimationController(vsync: this, duration: duration2000)
      ..forward();
    _stickController = AnimationController(vsync: this, duration: duration2000);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduceMotion = context.reduceMotion;
    if (_hasAppliedMotion && reduceMotion == _reduceMotion) return;
    _hasAppliedMotion = true;
    _reduceMotion = reduceMotion;

    if (_reduceMotion) {
      _stickController.stop();
    } else if (_isVisible) {
      _stickController.repeat();
    }
  }

  @override
  void dispose() {
    _stickController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  void _handleVisibility(VisibilityInfo info) {
    if (!mounted) return;
    final bool isVisible = info.visibleFraction > 0.01;
    if (isVisible == _isVisible) return;
    _isVisible = isVisible;

    if (_reduceMotion) return;
    if (isVisible) {
      if (!_stickController.isAnimating) _stickController.repeat();
    } else if (_stickController.isAnimating) {
      _stickController.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    // A full-viewport title pushes the actual portfolio content below the fold.
    // Keep the hero moment, but leave the first project cards discoverable.
    final double headerHeight =
        (screenHeight(context) * 0.4).clamp(260.0, 420.0).toDouble();
    // Theme typography already honors the user's text scale setting. Clamp the
    // maximum scale so the fixed-height header cannot overflow, instead of
    // deriving the font size from the viewport width.
    final TextStyle tabletHeadingStyle =
        Theme.of(context).textTheme.displaySmall!.copyWith(
              fontWeight: FontWeight.bold,
              color: kCoralPink,
            );

    return VisibilityDetector(
      key: const ValueKey('page_header'),
      onVisibilityChanged: _handleVisibility,
      child: SizedBox(
        width: screenWidth(context),
        height: headerHeight,
        child: Stack(
          children: <Widget>[
            Align(
              alignment: Alignment.center,
              child: Semantics(
                header: true,
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 2.0,
                  child: AnimatedTextSlideBoxTransition(
                    boxColor: kWhite,
                    coverColor: Theme.of(context).scaffoldBackgroundColor,
                    textStyle: getValueForScreenType<TextStyle>(
                        context: context,
                        desktop: Theme.of(context)
                            .textTheme
                            .displayMedium!
                            .copyWith(
                                fontWeight: FontWeight.bold, color: kWhite),
                        mobile: Theme.of(context)
                            .textTheme
                            .displaySmall!
                            .copyWith(
                                fontWeight: FontWeight.bold, color: kWhite),
                        tablet: tabletHeadingStyle),
                    controller: _titleController,
                    text: widget.headingText,
                  ),
                ),
              ),
            ),
            if (!_reduceMotion)
              AnimatedSlideBox(
                controller: _stickController,
                height: s64,
                isVertical: true,
                coverColor: kGold,
                boxColor: kPrimary,
                visibleBoxCurve: Curves.fastLinearToSlowEaseIn,
                width: s6,
              ).addAlign(alignment: Alignment.bottomCenter),
          ],
        ),
      ),
    );
  }
}
