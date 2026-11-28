# Portfolio engineering audit

Living record for the project. The numbers below were measured on
`improvement/portfolio-quality-overhaul` (Flutter 3.50.0, Dart 3.14) and replace
the pre-overhaul baseline this document used to hold. Historical notes are
marked as such; everything else is current.

## Current verified status

| Check | Result |
| --- | --- |
| `dart format --output=none --set-exit-if-changed lib test` | 131 files, 0 changed |
| `dart analyze` | no issues |
| `flutter test` | 183 tests passed |
| `flutter test --tags golden` | 9 golden tests passed |
| `flutter test --coverage` | 3455/3851 lines, 89.72% |
| `flutter build web` | success (~60s) |
| `flutter build web --wasm` | success (~60s) |
| Web payload | `main.dart.js` 2.98 MB, 889 KB gzip; `build/web` ~45 MB with CanvasKit |

Coverage on the files that hold logic:

| File | Coverage |
| --- | --- |
| `lib/data/asset_json_repository.dart` | 91.0% |
| `lib/data/project_repository.dart` | 100% |
| `lib/data/experience_repository.dart` | 100% |
| `lib/extensions/string_ex.dart` | 100% |
| `lib/extensions/datetime_ex.dart` | 100% |
| `lib/ui/views/contact/contact_viewmodel.dart` | 100% |
| `lib/ui/views/experience/experience_viewmodel.dart` | 100% |
| `lib/ui/views/projects/projects_viewmodel.dart` | 98.3% |

The remaining low-coverage files are declarative (`constant_sizes.dart`),
generated (`app.router.dart`), or thin wrapper code exercised indirectly
(`portfolio_navigation.dart`).

## Architecture (current)

- Stacked MVVM with a generated router and locator; `Wrapper` owns the app bar,
  menu, wipe transition and navigation lock.
- `AssetJsonRepository<T>` is the single content-loading implementation:
  optional remote source, bundled-asset fallback, decoding, list-shape
  validation, non-map entry skipping, failure classification
  (`ContentFailure.assetUnavailable` / `malformedJson` / `invalidShape`) and a
  static cache keyed by bundle identity plus asset path.
- `ProjectRepository` and `ExperienceRepository` are thin subclasses that supply
  `mapEntry` only. `fetchProjects()` / `fetchExperiences()` remain the public
  entry points, and `clearCache()` is preserved for tests.
- Content failures propagate as `ContentLoadException`. View models translate
  them into visitor-facing copy with a retry; exception text is only logged.
  A valid `[]` is a separate, non-error empty state.
- Models live in `lib/model/`; the data layer no longer imports UI widgets.
  `ProjectItemData` uses `Colors.black` / `Colors.grey` for its fallbacks so it
  has no dependency on the UI palette.
- `AboutView` is a plain `StatelessWidget`; the empty `AboutViewModel` and the
  `ViewModelWidget` wrappers were removed.

## Design system (current)

- One `portfolioTheme` instance is built once (`theme_ex.dart`); `context.theme()`
  returns the cached object rather than rebuilding a `ThemeData` per call.
- Palette: warm obsidian ground, three surface levels, warm off-white ink, gold
  primary, sage secondary, coral accent. Measured contrast against
  `kGround` / `kSurface` / `kSurfaceElevated`:
  - `kInkSubtle` `#9A9184`: 5.96 / 5.33 / 4.88 — AA for small text.
  - `kInkMuted` `#A79E92`: 7.01 / 6.27 / 5.74.
  - `kGold` `#E8B04B`: 9.47 / 8.47 / 7.76.
  - `kSage` `#A8C6A0`: 9.92 / 8.87 / 8.13.
  (Historical: the old `kInkSubtle` was about 3.3:1, below AA.)
- Typography is JetBrains Mono with a shared scale that carries line height and
  letter spacing; spacing uses the numeric `s4`…`s400` scale.

## Accessibility and interaction

- Keyboard: menu opens/closes with focus restoration, Escape closes the menu and
  the project dialog, arrow keys move through case-study screenshots, and the
  logo/card actions are focusable `InkWell`s with visible focus colours.
- Touch targets are at least 44 px for card actions, gallery arrows and social
  links (historical: ~28 px icon actions).
- Reduced motion is respected by the wrapper wipe, hover transforms, gallery
  transitions and the web splash screen.
- Text scaling is covered by tests at 130% and 200% from 320 px through 1920 px,
  including short landscape. One real defect this pass found: the wide lead
  project card had a fixed height and clipped content by 9 px at 200% text. The
  lead card now sizes to its content; two-column cards keep the fixed height so
  rows align.

## Web

- Path URL strategy; hosts must rewrite unknown paths to `index.html`.
- `web/index.html` declares canonical, Open Graph (`og:url`, `og:site_name`,
  `og:image` with width/height/alt) and Twitter (`summary_large_image`)
  metadata. `web/social-preview.png` is a 1200×630 card built from the palette.
- `web/robots.txt` allows crawling, excludes `/404`, and points at
  `web/sitemap.xml`, which lists the five real routes.
- `test/web/web_metadata_test.dart` keeps metadata, robots, sitemap and the
  router route constants in sync.
- `web/index.html` also ships a `<noscript>` block with contact details, so a
  crawler or a visitor without JavaScript does not stare at the splash forever.
- Deployment origin is unresolved: the repository contains no domain
  configuration, so `https://portfolio.example.com` is used as a documented
  placeholder and `tool/set_site_origin.dart` rewrites it in one step. It is a
  release blocker, not a finished value.

## Test suite

- Unit and widget: repositories (cache hits, invalidation, failure categories,
  remote fallback), models, view models, launch helpers, clipboard timers, date
  formatting, navigation/menu, accessibility, responsive layouts, web metadata.
- Goldens: home, projects, experience and contact at 1440×900 and 390×844, plus
  the original 1920×1080 home. Content is cached and artwork decoded before the
  screenshot; the projects header's continuous animation is pumped one fixed
  frame instead of `pumpAndSettle`.
- CI: `.github/workflows/ci.yml` runs format, analyze, sitemap validation,
  logic tests, goldens, and both web builds, uploading golden failures and the
  coverage report.

## Known open items

1. **Deployment origin** — run
   `dart run tool/set_site_origin.dart <origin>` before release; it rewrites the
   four files that carry the placeholder.
2. **Golden portability** — baselines were generated on Linux. Different Skia
   versions or font hinting can shift antialiasing on other platforms; CI runs
   the same Linux target so the gate is meaningful there.
3. **Bundle size** — the web build ships the CanvasKit runtime (~37 MB in
   `build/web/canvaskit`). Serving CanvasKit from a CDN or enabling the wasm
   build in production would change first-load behaviour; neither is configured
   here.
4. **No runtime error monitoring** — load failures are logged with
   `dart:developer` only. Nothing reports unexpected exceptions from a deployed
   visitor session.
5. **CI has not run remotely** — the workflow is validated locally only.
