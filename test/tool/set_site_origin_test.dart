import 'package:flutter_test/flutter_test.dart';

import '../../tool/set_site_origin.dart';

void main() {
  group('normalizeOrigin', () {
    test('accepts https and http origins', () {
      expect(normalizeOrigin('https://muhammadarshad.dev'),
          'https://muhammadarshad.dev');
      expect(normalizeOrigin('http://localhost:8080'), 'http://localhost:8080');
    });

    test('trims whitespace and a trailing slash', () {
      expect(
        normalizeOrigin('  https://muhammadarshad.dev/  '),
        'https://muhammadarshad.dev',
      );
    });

    test('rejects a missing scheme', () {
      expect(
          () => normalizeOrigin('muhammadarshad.dev'), throwsFormatException);
      expect(
          () => normalizeOrigin('//muhammadarshad.dev'), throwsFormatException);
    });

    test('rejects non-http schemes', () {
      expect(() => normalizeOrigin('ftp://muhammadarshad.dev'),
          throwsFormatException);
      expect(() => normalizeOrigin('mailto:someone@example.com'),
          throwsFormatException);
    });

    test('accepts a subpath and drops a trailing slash', () {
      expect(
        normalizeOrigin('https://leywino.github.io/portfolio/'),
        'https://leywino.github.io/portfolio',
      );
    });

    test('rejects a query or fragment', () {
      expect(() => normalizeOrigin('https://example.com/?a=1'),
          throwsFormatException);
      expect(() => normalizeOrigin('https://example.com/#top'),
          throwsFormatException);
    });
  });

  group('readCurrentOrigin', () {
    test('reads the constant from the metadata test source', () {
      expect(
        readCurrentOrigin("const String kSiteOrigin = 'https://example.org';"),
        'https://example.org',
      );
    });

    test('throws when the constant is missing', () {
      expect(() => readCurrentOrigin('void main() {}'), throwsFormatException);
    });
  });

  group('rewriteOrigin', () {
    test('replaces every occurrence in a file', () {
      const String source = '<loc>https://old.test/</loc>\n'
          'Sitemap: https://old.test/sitemap.xml\n';

      expect(
        rewriteOrigin(source, 'https://old.test', 'https://new.test'),
        '<loc>https://new.test/</loc>\nSitemap: https://new.test/sitemap.xml\n',
      );
    });

    test('leaves unrelated content untouched', () {
      const String source = '<title>Muhammad Arshad</title>';

      expect(
        rewriteOrigin(source, 'https://old.test', 'https://new.test'),
        source,
      );
    });
  });
}
