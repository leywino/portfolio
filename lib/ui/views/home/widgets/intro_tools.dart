import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

class IntroTools extends StatelessWidget {
  const IntroTools({super.key});

  @override
  Widget build(BuildContext context) {
    const double iconSize = 32;

    return const Wrap(
      spacing: s20,
      runSpacing: s12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        SvgIcon(
          assetName: kaDart,
          size: iconSize,
          toolName: "Dart",
        ),
        SvgIcon(
          assetName: kaFlutter,
          size: iconSize,
          toolName: "Flutter",
        ),
        SvgIcon(
          assetName: kaKotlin,
          size: iconSize,
          toolName: "Kotlin",
        ),
        SvgIcon(
          assetName: kaPython,
          size: iconSize,
          toolName: "Python",
        ),
      ],
    );
  }
}

class SvgIcon extends StatelessWidget {
  final String assetName;
  final String toolName;
  final double size;

  const SvgIcon(
      {super.key,
      required this.assetName,
      required this.toolName,
      required this.size});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: toolName,
      child: SvgPicture.asset(
        assetName,
        width: size,
        height: size,
        semanticsLabel: toolName,
        errorBuilder: (
          BuildContext context,
          Object error,
          StackTrace? stackTrace,
        ) {
          // A missing tool glyph degrades to a neutral icon instead of
          // throwing during the SVG build pass.
          return SizedBox.square(
            dimension: size,
            child: Icon(
              Icons.code_rounded,
              size: size * 0.8,
              color: kInkMuted,
            ),
          );
        },
      ),
    );
  }
}
