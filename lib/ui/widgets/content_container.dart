import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

/// Shared page measure: gutter, max-width column, gutter.
///
/// [padding] sits inside the gutter, so it never removes the page margin.
class ContentContainer extends StatelessWidget {
  const ContentContainer({
    super.key,
    required this.child,
    this.maxWidth = kContentMaxWidth,
    this.padding,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final double gutter = pageGutter(width);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: gutter),
      child: Padding(
        padding:
            padding ?? EdgeInsets.symmetric(vertical: width >= 950 ? s24 : s16),
        child: Align(
          alignment: alignment,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      ),
    );
  }
}
