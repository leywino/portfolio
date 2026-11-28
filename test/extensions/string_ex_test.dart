import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/string_ex.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

/// Records launches instead of opening applications or browser tabs.
class _FakeUrlLauncher extends UrlLauncherPlatform
    with MockPlatformInterfaceMixin {
  final List<String> launched = <String>[];
  LaunchOptions? lastOptions;
  bool result = true;
  Object? error;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    lastOptions = options;
    if (error != null) throw error!;
    return result;
  }

  @override
  Future<bool> supportsMode(PreferredLaunchMode mode) async => true;

  @override
  Future<bool> supportsCloseForMode(PreferredLaunchMode mode) async => true;

  @override
  LinkDelegate? get linkDelegate => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeUrlLauncher launcher;

  setUp(() {
    launcher = _FakeUrlLauncher();
    UrlLauncherPlatform.instance = launcher;
  });

  group('launchWebsite', () {
    test('opens an absolute URL in an external application', () async {
      final bool launched =
          await 'https://example.com/work?ref=portfolio'.launchWebsite();

      expect(launched, isTrue);
      expect(launcher.launched,
          <String>['https://example.com/work?ref=portfolio']);
      expect(
          launcher.lastOptions?.mode, PreferredLaunchMode.externalApplication);
    });

    test('trims surrounding whitespace before launching', () async {
      await '  https://example.com  '.launchWebsite();

      expect(launcher.launched.single, 'https://example.com');
    });

    test('does not call the platform for empty input', () async {
      expect(await ''.launchWebsite(), isFalse);
      expect(await '   '.launchWebsite(), isFalse);
      expect(launcher.launched, isEmpty);
    });

    test('does not call the platform for an unparseable URL', () async {
      expect(await 'not a url'.launchWebsite(), isFalse);
      expect(launcher.launched, isEmpty);
    });

    test('rejects a scheme-less URL instead of launching a relative path',
        () async {
      expect(await 'example.com/work'.launchWebsite(), isFalse);
      expect(await 'www.example.com'.launchWebsite(), isFalse);
      expect(launcher.launched, isEmpty);
    });

    test('reports when the platform declines to open the URL', () async {
      launcher.result = false;

      expect(await 'https://example.com'.launchWebsite(), isFalse);
    });

    test('swallows platform failures instead of crashing the page', () async {
      launcher.error = StateError('no browser');

      expect(await 'https://example.com'.launchWebsite(), isFalse);
    });
  });

  group('launchEmail', () {
    test('builds a mailto URL with an encoded subject', () async {
      final bool launched = await 'mhdarshaddeveloper@gmail.com'.launchEmail();

      expect(launched, isTrue);
      expect(
        launcher.launched.single,
        'mailto:mhdarshaddeveloper@gmail.com'
        '?subject=Project%20inquiry%20from%20your%20portfolio',
      );
    });

    test('trims the address and keeps the mailto scheme', () async {
      await '  someone@example.com  '.launchEmail();

      expect(
          launcher.launched.single, startsWith('mailto:someone@example.com'));
    });

    test('does not launch an empty address', () async {
      expect(await ''.launchEmail(), isFalse);
      expect(await '   '.launchEmail(), isFalse);
      expect(launcher.launched, isEmpty);
    });

    test('swallows platform failures', () async {
      launcher.error = StateError('no mail client');

      expect(await 'someone@example.com'.launchEmail(), isFalse);
    });
  });

  group('textSize', () {
    test('measures a single line with the provided style', () {
      final Size size = 'Hello'.textSize(style: const TextStyle(fontSize: 20));

      expect(size.width, greaterThan(0));
      expect(size.height, greaterThan(0));
    });

    test('reports more height when the text wraps', () {
      final TextStyle style = const TextStyle(fontSize: 20);
      final Size single = 'one two three four'.textSize(style: style);
      final Size wrapped = 'one two three four'.textSize(
        style: style,
        maxLines: 4,
        maxWidth: 20,
      );

      expect(wrapped.height, greaterThan(single.height));
    });
  });

  group('formatting helpers', () {
    test('removeAssetPrefix strips the asset root', () {
      expect('assets/images/a.webp'.removeAssetPrefix(), 'images/a.webp');
      expect('images/a.webp'.removeAssetPrefix(), 'images/a.webp');
    });

    test('prefix helpers keep their markers', () {
      expect('7'.prefixZero(), '07');
      expect('value'.prefixHash(), '#   value');
      expect('value'.prefixDash(), '-   value');
      expect('value'.prefixLink(), '🔗   value');
      expect('value'.prefixSlash(), '/   value');
      expect('value'.addDoubleQuote(), '“value”');
    });
  });
}
