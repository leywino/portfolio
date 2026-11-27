import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:visibility_detector/visibility_detector.dart';

extension WidgetEx on Widget {
  Padding addPadding({required EdgeInsetsGeometry edgeInsets}) {
    return Padding(
      padding: edgeInsets,
      child: this,
    );
  }

  Widget addCenter() {
    return Center(
      child: this,
    );
  }

  Widget addExpanded({int? flex}) {
    return Expanded(
      flex: flex ?? 1,
      child: this,
    );
  }

  Widget addAlign({
    required AlignmentGeometry alignment,
  }) {
    return Align(
      alignment: alignment,
      child: this,
    );
  }

  Widget addSizedBox({
    double? width,
    double? height,
  }) {
    return SizedBox(
      width: width,
      height: height,
      child: this,
    );
  }

  Widget addConstrainedBox({
    double? minWidth,
    double? maxWidth,
    double? minHeight,
    double? maxHeight,
  }) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minWidth ?? 0,
        maxWidth: maxWidth ?? double.infinity,
        minHeight: minHeight ?? 0,
        maxHeight: maxHeight ?? double.infinity,
      ),
      child: this,
    );
  }

  Widget addSingleChildScrollView({
    ScrollController? controller,
  }) {
    return SingleChildScrollView(
      controller: controller,
      child: this,
    );
  }

  Widget addContainer({
    double? width,
    double? height,
    Color? color,
    BoxDecoration? decoration,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: decoration,
      color: color,
      margin: margin,
      padding: padding,
      child: this,
    );
  }

  Widget addHero({required Object tag}) {
    return Hero(
      tag: tag,
      child: this,
    );
  }

  Widget addOpacity({required double opacity}) {
    return Opacity(
      opacity: opacity,
      child: this,
    );
  }

  Widget addInkWell({
    required VoidCallback onTap,
    MouseCursor? cursor,
    bool excludeFromSemantics = false,
    Color? focusColor,
  }) {
    return InkWell(
      onTap: onTap,
      mouseCursor: cursor,
      excludeFromSemantics: excludeFromSemantics,
      focusColor: focusColor,
      child: this,
    );
  }

  Widget addScrollView({ScrollPhysics? physics, ScrollController? controller}) {
    return SingleChildScrollView(
      physics: physics,
      controller: controller,
      child: this,
    );
  }

  Widget addVisibilityDetector({
    Key? key,
    required Function(VisibilityInfo) onDetectVisibility,
  }) {
    // A generated [UniqueKey] here would recreate the detector's state on every
    // rebuild, resetting visibility thresholds and re-firing callbacks.
    return VisibilityDetector(
      key: key ?? const ValueKey<String>('visibility_detector'),
      onVisibilityChanged: onDetectVisibility,
      child: this,
    );
  }
}

extension WidgetListEx on List<Widget> {
  Widget addStack({AlignmentGeometry? alignment, StackFit? fit}) {
    return Stack(
      fit: fit ?? StackFit.loose,
      alignment: alignment ?? AlignmentDirectional.topStart,
      children: this,
    );
  }

  Widget addColumn({
    MainAxisAlignment? mainAxisAlignment,
    CrossAxisAlignment? crossAxisAlignment,
    MainAxisSize? mainAxisSize,
  }) {
    return Column(
      mainAxisAlignment: mainAxisAlignment ?? MainAxisAlignment.start,
      crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.center,
      mainAxisSize: mainAxisSize ?? MainAxisSize.max,
      children: this,
    );
  }

  Widget addRow({
    MainAxisAlignment? mainAxisAlignment,
    CrossAxisAlignment? crossAxisAlignment,
    MainAxisSize? mainAxisSize,
  }) {
    return Row(
      mainAxisAlignment: mainAxisAlignment ?? MainAxisAlignment.start,
      crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.center,
      mainAxisSize: mainAxisSize ?? MainAxisSize.max,
      children: this,
    );
  }

  Widget addDesktopRowMobileColumn(
    BuildContext context, {
    MainAxisSize mSize = MainAxisSize.min,
    MainAxisAlignment mainAxisAlignment = MainAxisAlignment.start,
    CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
  }) {
    return context.adaptive<Widget>(
      addColumn(
        mainAxisSize: mSize,
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
      ),
      addRow(
        mainAxisSize: mSize,
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
      ),
      // md: addColumn(
      //   mainAxisSize: mSize,
      //   mainAxisAlignment: mainAxisAlignment,
      //   crossAxisAlignment: crossAxisAlignment,
      // ),
    );
  }

  Widget addWrap({
    double spacing = 0.0,
    double vSpacing = 0.0,
    WrapAlignment alignment = WrapAlignment.start,
    WrapCrossAlignment crossAxisAlignment = WrapCrossAlignment.start,
  }) {
    return Wrap(
      spacing: spacing,
      runSpacing: vSpacing,
      alignment: alignment,
      crossAxisAlignment: crossAxisAlignment,
      children: this,
    );
  }

  Widget addListView({
    Key? key,
    Axis? scrollDirection,
    ScrollPhysics? physics,
    bool? shrinkWrap,
    ScrollController? controller,
    EdgeInsetsGeometry? padding,
  }) {
    return ListView(
      key: key,
      scrollDirection: scrollDirection ?? Axis.vertical,
      physics: physics,
      controller: controller,
      shrinkWrap: shrinkWrap ?? false,
      padding: padding,
      children: this,
    );
  }
}
