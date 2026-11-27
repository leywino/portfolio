import 'package:material_ui/material_ui.dart';

/// Width-driven responsive helpers.
///
/// `responsive_builder` 0.7.1 imports `dart:io` in its device-width helper.
/// On Flutter web that throws `Unsupported operation:
/// Platform._operatingSystem`, blanking the page before first paint. These
/// local equivalents keep the same API surface while using only `MediaQuery`.
///
/// Breakpoints: mobile < 600, tablet 600–949, desktop >= 950.
enum DeviceScreenType { watch, mobile, tablet, desktop }

DeviceScreenType getDeviceType(Size size) {
  final double width = size.width;
  if (width >= 950) return DeviceScreenType.desktop;
  if (width >= 600) return DeviceScreenType.tablet;
  if (width < 300) return DeviceScreenType.watch;
  return DeviceScreenType.mobile;
}

T getValueForScreenType<T>({
  required BuildContext context,
  required T mobile,
  T? tablet,
  T? desktop,
}) {
  switch (getDeviceType(MediaQuery.sizeOf(context))) {
    case DeviceScreenType.desktop:
      return desktop ?? tablet ?? mobile;
    case DeviceScreenType.tablet:
      return tablet ?? mobile;
    case DeviceScreenType.watch:
    case DeviceScreenType.mobile:
      return mobile;
  }
}

class ScreenTypeLayout extends StatelessWidget {
  const ScreenTypeLayout.builder({
    super.key,
    this.mobile,
    this.tablet,
    this.desktop,
    this.watch,
  });

  final WidgetBuilder? mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder? desktop;
  final WidgetBuilder? watch;

  @override
  Widget build(BuildContext context) {
    final DeviceScreenType type = getDeviceType(MediaQuery.sizeOf(context));
    switch (type) {
      case DeviceScreenType.desktop:
        return (desktop ?? tablet ?? mobile ?? _fallback)(context);
      case DeviceScreenType.tablet:
        return (tablet ?? mobile ?? _fallback)(context);
      case DeviceScreenType.watch:
        return (watch ?? mobile ?? _fallback)(context);
      case DeviceScreenType.mobile:
        return (mobile ?? _fallback)(context);
    }
  }

  static Widget _fallback(BuildContext context) => const SizedBox.shrink();
}
