import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_portfolio/app/app.dart';

String _read(String path) => File(path).readAsStringSync();

/// The canonical origin used by every absolute URL in `web/`.
///
/// It is a placeholder, not a production domain: example.com is reserved for
/// documentation. Change it in `web/index.html`, `web/robots.txt` and
/// `web/sitemap.xml` together, then update this constant.
const String kSiteOrigin = 'https://portfolio.example.com';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('web/index.html', () {
    late String html;

    setUpAll(() => html = _read('web/index.html'));

    test('declares an absolute canonical URL', () {
      expect(
        html,
        contains('<link rel="canonical" href="$kSiteOrigin/">'),
      );
    });

    test('declares absolute Open Graph and Twitter metadata', () {
      for (final String property in <String>[
        'og:url',
        'og:title',
        'og:description',
        'og:type',
        'og:site_name',
        'og:image',
        'og:image:width',
        'og:image:height',
      ]) {
        expect(
          html,
          contains('property="$property"'),
          reason: 'missing $property',
        );
      }
      for (final String name in <String>[
        'twitter:card',
        'twitter:title',
        'twitter:description',
        'twitter:image',
      ]) {
        expect(html, contains('name="$name"'), reason: 'missing $name');
      }

      expect(html, contains('content="$kSiteOrigin/social-preview.png"'));
      expect(html, contains('content="1200"'));
      expect(html, contains('content="630"'));
    });

    test('never references a social image by a relative path', () {
      expect(
        html,
        isNot(contains('property="og:image" content="icons/')),
      );
    });
  });

  group('social preview', () {
    test('exists at the path the metadata advertises', () async {
      final File file = File('web/social-preview.png');
      expect(file.existsSync(), isTrue);

      final Uint8List bytes = await file.readAsBytes();
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frame = await codec.getNextFrame();
      expect(frame.image.width, 1200);
      expect(frame.image.height, 630);
      frame.image.dispose();
      codec.dispose();
    });
  });

  group('web/robots.txt', () {
    test('allows crawling and points at an absolute sitemap', () {
      final String robots = _read('web/robots.txt');
      expect(robots, contains('User-agent: *'));
      expect(robots, contains('Allow: /'));
      expect(robots, contains('Sitemap: $kSiteOrigin/sitemap.xml'));
    });
  });

  group('web/sitemap.xml', () {
    late String sitemap;

    setUpAll(() => sitemap = _read('web/sitemap.xml'));

    test('lists exactly the five real routes', () {
      final List<String> locs = RegExp(r'<loc>(.*?)</loc>')
          .allMatches(sitemap)
          .map((RegExpMatch m) => m.group(1)!)
          .toList();

      expect(
        locs,
        <String>[
          '$kSiteOrigin${Routes.home}',
          '$kSiteOrigin${Routes.projectsView}',
          '$kSiteOrigin${Routes.experienceView}',
          '$kSiteOrigin${Routes.aboutView}',
          '$kSiteOrigin${Routes.contactView}',
        ],
      );
      // The 404 redirect target is not a page and must not be indexed.
      expect(locs, isNot(contains('$kSiteOrigin${Routes.unknownView}')));
    });

    test('every entry is an absolute URL on the canonical origin', () {
      final Iterable<String> locs = RegExp(r'<loc>(.*?)</loc>')
          .allMatches(sitemap)
          .map((RegExpMatch m) => m.group(1)!);

      for (final String loc in locs) {
        final Uri? uri = Uri.tryParse(loc);
        expect(uri, isNotNull, reason: loc);
        expect(uri!.hasScheme, isTrue, reason: loc);
        expect(uri.host, Uri.parse(kSiteOrigin).host, reason: loc);
      }
    });

    test('is well formed and closes every element', () {
      // Lightweight structural check; CI also validates the XML with a parser.
      expect(sitemap.trimLeft(), startsWith('<?xml version="1.0"'));
      expect(sitemap, contains('<urlset xmlns='));
      expect(sitemap, contains('</urlset>'));
      final int opens = RegExp(r'<url>').allMatches(sitemap).length;
      final int closes = RegExp(r'</url>').allMatches(sitemap).length;
      expect(opens, closes);
      expect(opens, 5);
    });
  });
}
