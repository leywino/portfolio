import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/animated_slide_box.dart';
import 'package:personal_portfolio/ui/widgets/animated_text_slide_box_transition.dart';
import 'package:responsive_builder/responsive_builder.dart';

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

  @override
  void initState() {
    super.initState();
    _titleController = AnimationController(vsync: this, duration: duration2000)
      ..forward();
    _stickController = AnimationController(vsync: this, duration: duration2000)
      ..repeat();
  }

  @override
  void dispose() {
    _stickController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A full-viewport title pushes the actual portfolio content below the fold.
    // Keep the hero moment, but leave the first project cards discoverable.
    final double headerHeight =
        (screenHeight(context) * 0.6).clamp(340.0, 620.0).toDouble();

    return SizedBox(
      width: screenWidth(context),
      height: headerHeight,
      child: Stack(
        children: [
          // Align(
          //   alignment: Alignment.center,
          //   child: Image.asset(
          //     ImagePath.WORKS,
          //     fit: BoxFit.cover,
          //   ),
          // ),
          Align(
            alignment: Alignment.center,
            child: AnimatedTextSlideBoxTransition(
              boxColor: kWhite,
              coverColor: Theme.of(context).scaffoldBackgroundColor,
              textStyle: getValueForScreenType<TextStyle>(
                  context: context,
                  desktop: Theme.of(context)
                      .textTheme
                      .displayMedium!
                      .copyWith(fontWeight: FontWeight.bold, color: kWhite),
                  mobile: Theme.of(context)
                      .textTheme
                      .displaySmall!
                      .copyWith(fontWeight: FontWeight.bold, color: kWhite),
                  tablet: Theme.of(context).textTheme.displaySmall!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: kCoralPink,
                        fontSize: screenWidth(context) * 0.044,
                      )),
              controller: _titleController,
              text: widget.headingText,
            ),
          ),
          AnimatedSlideBox(
            controller: _stickController,
            height: headerHeight * 0.3,
            isVertical: true,
            coverColor: kGold,
            boxColor: kPrimary,
            visibleBoxCurve: Curves.fastLinearToSlowEaseIn,
            width: s6,
          ).addAlign(alignment: Alignment.bottomCenter),
        ],
      ),
    );
  }
}
