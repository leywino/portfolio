import 'package:material_ui/material_ui.dart';

extension ContextResponsiveExtension on BuildContext {
  T adaptive<T>(T mobile, T desktop, [T? tablet]) {
    final width = MediaQuery.of(this).size.width;

    if (width < 600) {
      return mobile;
    } else if (width >= 600 && width < 950) {
      return tablet ?? desktop;
    } else {
      return desktop;
    }
  }
}


double widthOfScreen(BuildContext context) {
  return MediaQuery.of(context).size.width;
}

double heightOfScreen(BuildContext context) {
  return MediaQuery.of(context).size.height;
}

double assignHeight(
  BuildContext context,
  double fraction, {
  double additions = 0,
  double subs = 0,
}) {
  return (heightOfScreen(context) - (subs) + (additions)) * fraction;
}

//
double assignWidth(
  BuildContext context,
  double fraction, {
  double additions = 0,
  double subs = 0,
}) {
  return (widthOfScreen(context) - (subs) + (additions)) * fraction;
}