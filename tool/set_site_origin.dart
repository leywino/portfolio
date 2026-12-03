// Sets the deployment URL used by `web/` metadata. It may include a subpath,
// for example a GitHub Pages project site.
//
//   dart run tool/set_site_origin.dart https://muhammadarshad.dev
//   dart run tool/set_site_origin.dart https://leywino.github.io/portfolio
import 'dart:io';

/// Files that contain the canonical site URL.
const List<String> originFiles = <String>[
  'web/index.html',
  'web/robots.txt',
  'web/sitemap.xml',
  'test/web/web_metadata_test.dart',
];

/// Accepts an http(s) URL with an optional subpath; no query or fragment.
/// A trailing slash is dropped so callers can append routes directly.
String normalizeOrigin(String raw) {
  final String value = raw.trim();
  final Uri? uri = Uri.tryParse(value);
  if (uri == null ||
      !uri.hasScheme ||
      !uri.hasAuthority ||
      (uri.scheme != 'http' && uri.scheme != 'https')) {
    throw FormatException(
      'Expected an absolute http(s) URL, got "$raw".',
    );
  }
  if (uri.hasQuery || uri.hasFragment) {
    throw FormatException(
      'Site URL must not contain a query or fragment: "$raw".',
    );
  }
  final String path = uri.path;
  if (path.isEmpty || path == '/') {
    return uri.origin;
  }
  final String basePath =
      path.endsWith('/') ? path.substring(0, path.length - 1) : path;
  return '${uri.origin}$basePath';
}

/// Reads the site URL currently declared by the metadata test.
String readCurrentOrigin(String metadataTestSource) {
  final RegExpMatch? match = RegExp(
    r"kSiteOrigin = '([^']+)'",
  ).firstMatch(metadataTestSource);
  if (match == null) {
    throw const FormatException(
      'Could not find kSiteOrigin in test/web/web_metadata_test.dart.',
    );
  }
  return match.group(1)!;
}

/// Replaces every occurrence of [from] with [to].
String rewriteOrigin(String content, String from, String to) =>
    content.replaceAll(from, to);

void main(List<String> arguments) {
  if (arguments.length != 1) {
    stderr.writeln(
      'Usage: dart run tool/set_site_origin.dart <site-url>\n'
      '  e.g. dart run tool/set_site_origin.dart https://muhammadarshad.dev\n'
      '       dart run tool/set_site_origin.dart https://leywino.github.io/portfolio',
    );
    exitCode = 64;
    return;
  }

  final String origin;
  try {
    origin = normalizeOrigin(arguments.single);
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = 64;
    return;
  }

  final File testFile = File(originFiles.last);
  final String testSource = testFile.readAsStringSync();
  final String previous = readCurrentOrigin(testSource);

  if (previous == origin) {
    stdout.writeln('Site URL is already $origin; nothing to do.');
    return;
  }

  for (final String path in originFiles) {
    final File file = File(path);
    if (!file.existsSync()) {
      stderr.writeln('Missing file: $path');
      exitCode = 66;
      return;
    }
    final String content = file.readAsStringSync();
    if (!content.contains(previous)) {
      stderr.writeln('$path does not reference $previous; fix it manually.');
      exitCode = 65;
      return;
    }
    file.writeAsStringSync(rewriteOrigin(content, previous, origin));
    stdout.writeln('Updated $path');
  }

  stdout.writeln('Canonical site URL is now $origin.');
  stdout.writeln('Run: flutter test test/web/web_metadata_test.dart');
}
