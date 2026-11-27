# personal_portfolio

Portfolio of Muhammad Arshad — a Flutter developer building Android and web
products. The site is a Flutter web application with a warm, editorial visual
system and the same codebase shipping to Android.

## Stack

- Flutter 3.50 / Dart 3.14
- Stacked (`stacked`, `stacked_services`) with a generated router and locator
- Flutter Web as the primary target; Android is supported
- Project content is data-driven from `assets/data/projects.json`

## Structure

```text
lib/
  app/            generated Stacked router and locator
  data/           project repository
  extensions/     context, theme, layout and formatting helpers
  ui/
    common/       palette, spacing, type scale, strings, responsive helpers
    views/        home, projects, about, experience, contact, wrapper
    widgets/      shared UI, motion and image primitives
assets/
  data/           projects.json
  images/         project artwork and brand assets
web/              index.html, manifest, icons
test/             unit, widget, navigation and golden tests
docs/             engineering audit
```

## Local development

```bash
flutter pub get
flutter run -d chrome
```

## Verification

```bash
dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test
flutter build web
flutter build web --wasm
```

Golden baselines live in `test/golden/goldens/`. Regenerate them only for an
intentional visual change:

```bash
flutter test --update-goldens test/golden/home_view_golden_test.dart
```

## Content updates

Add or edit projects in `assets/data/projects.json`. The same model drives the
home featured selection, the projects grid, the filter facets and the case-study
dialog; do not duplicate project copy in widgets.

## Web deployment

The app uses path-based URLs (`setPathUrlStrategy`). Configure the host to serve
`index.html` for unknown paths so direct links and browser refreshes work, for
example a rewrite from `/*` to `/index.html` with status 200. Build output is in
`build/web`.
