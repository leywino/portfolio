# personal_portfolio

Portfolio of Muhammad Arshad — a Flutter developer building Android and web
products. The site is a Flutter web application with a warm, editorial visual
system and the same codebase shipping to Android.

## Stack

- Flutter 3.50 / Dart 3.14
- Stacked (`stacked`, `stacked_services`) with a generated router and locator
- Material widgets from the standalone `material_ui` package
- Flutter Web as the primary target; Android is supported
- Project and experience content is data-driven from `assets/data/*.json`

## Structure

```text
lib/
  app/            generated Stacked router and locator
  data/           AssetJsonRepository plus the project and experience repositories
  model/          ProjectItemData, ExperienceEntry, route and social models
  extensions/     context, theme, layout, launch and formatting helpers
  ui/
    common/       palette, spacing, type scale, strings, responsive helpers
    views/        home, projects, about, experience, contact, wrapper
    widgets/      shared UI, motion and image primitives
assets/
  data/           projects.json, experience.json (and its schema README)
  images/         project artwork and brand assets
web/              index.html, robots.txt, sitemap.xml, social preview
test/             unit, widget, navigation, metadata and golden tests
docs/             engineering audits
.github/          CI workflow
```

Both repositories extend `AssetJsonRepository<T>`, which owns remote fallback,
JSON decoding, shape validation, error classification and a shared parse cache.
A malformed or missing content file surfaces an error state with a retry; only a
genuinely empty JSON array renders the empty state.

## Local development

```bash
flutter pub get
flutter run -d chrome
```

## Verification

These are the same commands `.github/workflows/ci.yml` runs on every pull
request and push to `main`:

```bash
dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test                        # everything, including goldens
flutter test --exclude-tags golden  # logic and widget tests
flutter test --tags golden          # visual baselines
flutter build web
flutter build web --wasm
```

Golden failures are uploaded as a CI artifact. Baselines live in
`test/golden/goldens/`: desktop (1440×900) and phone (390×844) for home,
projects, experience and contact, plus the original 1920×1080 home. Regenerate
them only for an intentional visual change:

```bash
flutter test --update-goldens --tags golden
```

Inspect the resulting images before committing new baselines.

## Content updates

- Projects: `assets/data/projects.json` drives the home featured selection, the
  projects grid, the filter facets and the case-study dialog.
- Experience: `assets/data/experience.json` drives the timeline; the schema is
  documented in `assets/data/experience.README.md`.

Do not duplicate project copy in widgets. Keep the JSON valid: a broken file is
reported in the UI now instead of silently rendering an empty page.

## Web deployment

The app uses path-based URLs (`setPathUrlStrategy`), so the host must serve
`index.html` for unknown paths (for example a `/*` → `/index.html` rewrite with
status 200) or direct links and refreshes will 404 before Flutter starts.

Before deploying, set the real origin in one step:

```bash
dart run tool/set_site_origin.dart https://your-domain.example
```

The helper validates the input and rewrites all four files that carry it
(`web/index.html`, `web/robots.txt`, `web/sitemap.xml` and
`test/web/web_metadata_test.dart`). The repository defines no production
domain, so `https://portfolio.example.com` is a documented placeholder rather
than an invented one. Build output goes to `build/web` (~45 MB, including the
CanvasKit runtime).
