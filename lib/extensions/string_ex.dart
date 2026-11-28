import 'dart:developer' as developer;

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

extension StringEx on String {
  /// Measures [this] with the same scaler the framework will render it with.
  ///
  /// [TextScaler] matters for layout that is animated by hand (for example the
  /// text reveal box): measuring with the unscaled font left the cover shorter
  /// than the rendered glyphs for users with larger accessibility text.
  Size textSize({
    required TextStyle? style,
    int maxLines = 1,
    double maxWidth = double.infinity,
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: this, style: style),
      maxLines: maxLines,
      textScaler: textScaler,
      textDirection: TextDirection.ltr,
    )..layout(minWidth: 0, maxWidth: maxWidth);
    final Size size = textPainter.size;
    textPainter.dispose();
    return size;
  }

  String removeAssetPrefix() {
    return replaceAll("assets/", "");
  }

  String prefixZero() {
    return '0$this';
  }

  String prefixHash() {
    return """#   $this""";
  }

  String prefixDash() {
    return """-   $this""";
  }

  String prefixLink() {
    return """🔗   $this""";
  }

  String prefixSlash() {
    return """/   $this""";
  }

  String addDoubleQuote() {
    return "“$this”";
  }

  /// Opens [this] as a URL, returning whether the platform accepted it.
  ///
  /// Failures are logged instead of thrown: link taps are fire-and-forget UI
  /// actions, and an unhandled async exception used to surface as a red screen
  /// when the OS rejected a malformed or unsupported URL.
  Future<bool> launchWebsite() async {
    final String value = trim();
    if (value.isEmpty) return false;

    final Uri? url = Uri.tryParse(value);
    // A relative string parses as a URI ("example.com" becomes a path), and
    // handing that to the platform silently fails, so require a scheme.
    if (url == null || !url.hasScheme) {
      developer.log(
        'launchWebsite: invalid or relative URL "$value"',
        name: 'StringEx',
      );
      return false;
    }
    return _launch(
      url,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
  }

  Future<bool> launchEmail() async {
    final String value = trim();
    if (value.isEmpty) return false;

    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: value,
      query: _encodeQueryParameters(<String, String>{
        'subject': 'Project inquiry from your portfolio',
      }),
    );
    return _launch(emailLaunchUri, mode: LaunchMode.externalApplication);
  }

  Future<bool> _launch(
    Uri url, {
    LaunchMode mode = LaunchMode.platformDefault,
    String? webOnlyWindowName,
  }) async {
    try {
      final bool launched = await launchUrl(
        url,
        mode: mode,
        webOnlyWindowName: webOnlyWindowName,
      );
      if (!launched) {
        developer.log(
          'launchUrl: platform declined to open $url',
          name: 'StringEx',
        );
      }
      return launched;
    } catch (error, stackTrace) {
      developer.log(
        'launchUrl: failed to open $url',
        name: 'StringEx',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((MapEntry<String, String> e) =>
            '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }
}
