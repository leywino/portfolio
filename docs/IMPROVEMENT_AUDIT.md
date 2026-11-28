# Portfolio improvement audit

Engineering pass on `improvement/portfolio-quality-overhaul`. Findings below
were verified against the source tree and the local toolchain (Flutter 3.50.0,
Dart 3.14) before any change was made.

Baseline at the start of this pass:

| Check | Result |
| --- | --- |
| `git status --short --branch` | clean, `main` ahead of `origin/main` by 34 |
| `git log --oneline -15` | last 15 commits are the 2026 design/perf overhaul |
| `dart format --output=none --set-exit-if-changed lib test` | 126 files, 0 changed |
| `dart analyze` | no issues |
| `flutter test` | 121 tests passed |
| `flutter test --coverage` | 3398/3873 lines, 87.7% |
| `flutter build web --release` | success, 60s; `main.dart.js` 2.98 MB / 888 KB gzip |

## Verified findings

### F1 — Projects content failures are swallowed (critical)

`lib/data/project_repository.dart` wrapped asset loading, decoding and mapping in
one `try` and returned `[]` for every failure. Consequences:

- `ProjectsViewModel.errorMessage` could never be non-null, so the error
  `StatusPanel` with `onAction: loadProjects` at
  `lib/ui/views/projects/sections/projects_list_section.dart:290` was dead code.
- A malformed or missing `projects.json` rendered the *empty* state
  ("No projects to show yet"), which reads as "this developer has no work".
- `test/repositories/project_repository_test.dart` asserted the swallowing
  behaviour for malformed JSON, a non-list root and a missing asset.
- Experience already behaves correctly: `ExperienceRepository` rethrows, and
  `ExperienceContent` shows an error panel with retry.

### F2 — No continuous integration

No `.github/` directory exists while `README.md` documents a five-command
verification pipeline. Nothing prevents a broken golden, an unformatted file or
a failing build from landing on `main`.

### F3 — Web metadata is incomplete

`web/index.html` has title/description/OG basics, but:

- `og:image` is the relative `icons/Icon-512.png`; social scrapers require an
  absolute URL, and 512×512 is not a 1.91:1 preview image.
- No `og:url`, `og:site_name`, canonical link, `twitter:card`, `twitter:*`.
- No `web/robots.txt` and no `web/sitemap.xml` for the five real routes.
- No deployment configuration in the repository (no `vercel.json`,
  `netlify.toml`, `firebase.json`, `CNAME`); the only external portfolio URL in
  the source (`https://ye-lwin-oo.vercel.app/`) is a credit link, not this
  app's origin. A canonical origin therefore cannot be derived.

### F4 — Duplicated repositories and a UI-owned model

- `ProjectRepository` and `ExperienceRepository` duplicate remote loading,
  fallback, decoding, mapping and caching (~80 lines each).
- Only `ExperienceRepository` caches, so the home page and the projects page
  each parse `projects.json` on first visit (`home_viewmodel.dart:11` and
  `projects_viewmodel.dart:11` construct separate repository instances), and
  every revisit re-parses.
- `ProjectItemData` was declared inside `lib/ui/widgets/project_item.dart`, so
  `lib/data/project_repository.dart` imported a UI widget file, and the model
  pulled its fallback colours (`kBlack`, `kGrey`) from UI constants.

### F5 — Coverage gaps where logic lives

| File | Baseline |
| --- | --- |
| `lib/data/project_repository.dart` | 60.6% |
| `lib/extensions/string_ex.dart` | 22.7% (launch helpers untested) |
| `lib/ui/views/contact/contact_viewmodel.dart` | 71.4%, no test file |
| `lib/extensions/path_ex.dart` | 0% |
| `lib/extensions/datetime_ex.dart` | 0% |

`path_ex.dart` is exported by `extensions.dart` but `createAnimatedPath` has no
call site in `lib` or `test`.

### F6 — Golden coverage is one desktop screenshot

`test/golden/home_view_golden_test.dart` is the only golden (1920×1080). The
projects, experience, contact and mobile layouts have no visual baseline.

### F7 — Small maintenance debt

- `logger: ^2.8.0` is declared but imported nowhere.
- `AboutViewModel` is an empty `BaseViewModel`; the three layout widgets exist
  only to satisfy `ViewModelWidget<AboutViewModel>`.
- `pubspec.yaml` still says `description: A new Flutter project.`
- `docs/portfolio-audit.md` documents a pre-overhaul baseline (theme rebuilt per
  `context.theme()` call, `kInkSubtle` at 3.3:1, 66 tests) that no longer
  matches the code.

## Additional findings discovered during the pass

- `ProjectsViewModel` stored `e.toString()` as the visitor-facing message,
  which would have leaked internal exception text into the UI once errors were
  propagated.
- `HomeViewModel.dispose()` logged `"homeviewmodel disposed"` on every
  navigation, noise in a release build's console.
- There is no canonical origin in the repository, so absolute metadata has to
  be parameterised and flagged as a deployment step rather than invented.
- `flutter test` runs goldens and unit tests together, so CI could not separate
  visual results from logic results (no tags configured).

## Proposed fixes and checkpoints

1. **Content errors** — remove the swallowing, classify failures in one typed
   exception, map it to friendly view-model copy, invert the tests, add
   loading/empty/error/retry coverage.
2. **Repository architecture** — move `ProjectItemData` to `lib/model/`,
   introduce `AssetJsonRepository<T>` for the shared load/fallback/decode/cache
   behaviour, keep `fetchProjects()` / `fetchExperiences()` public.
3. **Coverage** — shared-repository tests (cache, invalidation, fallback,
   malformed input), `string_ex`, `contact_viewmodel`, `datetime_ex`.
4. **CI** — `.github/workflows/ci.yml` matching the README commands, golden
   failure artifacts, tagged golden tests.
5. **SEO** — absolute OG/Twitter metadata, canonical, `robots.txt`,
   `sitemap.xml`, a 1200×630 preview image, all origin-dependent values marked
   as a deployment placeholder.
6. **Goldens** — desktop and mobile baselines for home, projects, experience
   and contact, with seeded repository caches and fixed viewports.
7. **Cleanup** — remove `logger`, remove `path_ex.dart`, drop
   `AboutViewModel`, fix the package description, refresh
   `docs/portfolio-audit.md`.

## Regression risks

- Propagating errors changes the Projects page's behaviour for a broken asset
  from "empty" to "retry"; the empty state must still appear for a valid `[]`.
- A shared cache must not leak results between an injected test bundle and the
  application bundle, and failures must not be cached.
- Moving `ProjectItemData` touches 14 imports; the public model shape and JSON
  round-trip must stay identical.
- Removing `AboutViewModel` changes `AboutView` from `StackedView` to a plain
  widget; router registration (`AboutView()` in `app.router.dart`) must still
  compile.
- Goldens are only meaningful if fonts, viewport, DPR and data are fixed;
  otherwise they will flake in CI.

## Implementation checkpoints

All work is on `improvement/portfolio-quality-overhaul`, one local commit per
checkpoint. Nothing was pushed.

| # | Checkpoint | Commit | Outcome |
| --- | --- | --- | --- |
| 1 | Content error handling + shared repository + model move | `d7bae9d` | `ContentLoadException` with three failure kinds; projects page error panel is reachable; model in `lib/model/`; shared cache |
| 2 | CI workflow | `e6d3006` | 12-step workflow, golden failure and coverage artifacts, golden test tag |
| 3 | Web metadata | `c6d2892` | canonical/OG/Twitter metadata, 1200×630 preview, robots, sitemap, metadata tests, sitemap validation step |
| 4 | Logic coverage | `eed1b89` | `string_ex`, `contact_viewmodel`, `datetime_ex` tests; scheme-less URLs rejected |
| 5 | Cleanup | `1de28f7` | removed `logger`, `path_ex.dart`, `AboutViewModel`; real package description |
| 6 | Goldens | `2b1c85e` | 7 new baselines (desktop + phone for four pages) |
| 7 | Copy consistency | `55038aa` | projects intro no longer names Groovy/TorrentSearch, which the grid does not show |
| 8 | Documentation | `68c8993` | README, `docs/portfolio-audit.md` and this record updated with verified numbers |
| 9 | Unused model fields | `cc4b39c` | five never-rendered fields removed; unknown JSON keys stay ignored |
| 10 | Failed-reload facets | `318797a` | categories and selection cleared with the list on error |
| 11 | Origin helper + no-JS fallback | `286d235` | one command sets the origin in all four files; `<noscript>` contact details |
| 12 | Comment trim | `2209d26` | 339 comment lines removed across 37 files, plus a dead sample block |
| 13 | Docs refresh | this commit | final measurements and remaining items |

## Problems fixed

1. **Silent project content failures** — a broken `projects.json` now shows
   "Couldn't load projects" plus a working retry instead of the empty state.
   Empty `[]` still renders the empty state.
2. **Dead error path** — `ProjectsViewModel.errorMessage` is reachable and
   carries friendly copy; `e.toString()` no longer leaks internals.
3. **Duplicate repositories** — one `AssetJsonRepository<T>` now owns loading,
   fallback, validation, caching and failure classification.
4. **Duplicate parsing** — home and projects share one cached parse; a second
   instance of either repository reuses it.
5. **Layering** — `ProjectItemData` moved to `lib/model/`, removing the
   `data → ui/widgets` import and the model's dependency on UI colours.
6. **Lead-card overflow** — the wide project card clipped content by 9 px at
   200% text on short landscape; it now sizes to its content.
7. **Relative URL launches** — `launchWebsite` rejects strings without a
   scheme instead of handing a relative path to the platform.
8. **Copy/content mismatch** — the projects intro named two projects the grid
   never shows.
9. **Stale filter state** — a failed reload kept the previous categories and
   selected filter, leaving chips above the error panel; both are cleared now.
10. **Dead model fields** — `imageSize`, the three nav/app-logo colours and
    `hasBeenReleased` were parsed and re-serialized but read by no widget. They
    are removed; unknown JSON keys are still ignored and covered by a test.
11. **Manual origin editing** — the canonical host lived in four files;
    `tool/set_site_origin.dart` validates and rewrites all of them together.
12. **Maintenance** — unused `logger` dependency, unused `path_ex.dart`, empty
    `AboutViewModel`, boilerplate package description and a stale audit removed
    or corrected, and 339 lines of over-written comments trimmed.

## Additional issues discovered

- The projects header runs a continuous, visibility-gated animation. It is
  intentional (scroll affordance) and reduced-motion aware, but it makes
  `pumpAndSettle` unusable on that page; the golden helper pumps a fixed frame.
- Five `ProjectItemData` fields were parsed and round-tripped but read by no
  widget. They are gone from the model now, and the content JSON keeps them
  harmlessly because unknown keys are ignored.

## Measurements

| Metric | Before | After |
| --- | --- | --- |
| Tests | 121 | 183 |
| Golden tests | 1 | 9 |
| Coverage (lines) | 87.7% | 89.72% |
| `project_repository.dart` | 60.6% | 100% |
| `string_ex.dart` | 22.7% | 100% |
| `contact_viewmodel.dart` | 71.4% | 100% |
| `datetime_ex.dart` | 0% | 100% |
| `path_ex.dart` | 0% | removed (unused) |
| `main.dart.js` | 2.98 MB / 888 KB gzip | 2.98 MB / 889 KB gzip |

Formatting, analysis, both web builds and XML validation all pass. The JS
payload did not change meaningfully; the new CSS-free SEO files and the
preview image are static assets.

## CI details

`.github/workflows/ci.yml`: push to `main`, pull requests to `main`, manual
`workflow_dispatch`; `permissions: contents: read`; concurrency cancel-in
progress; pinned Flutter `3.50.0` with action caching; steps for `pub get`,
format check, `flutter analyze`, sitemap XML validation, logic tests with
coverage, tagged golden tests, artifact upload on golden failure, coverage
artifact, `flutter build web` and `flutter build web --wasm`. No secrets or
private services are referenced.

## Remaining limitations

- The canonical origin is a placeholder: the repository contains no deployment
domain, so `https://portfolio.example.com` must be replaced before release
(`dart run tool/set_site_origin.dart <origin>` rewrites all four files).
Absolute social-preview URLs therefore cannot be verified against a live host
from here.
- Golden baselines were generated on Linux; a different Skia version on another
  OS may shift antialiasing.
- The CI workflow was validated locally (commands, YAML structure, tag
  filtering) but has not run on GitHub Actions until the branch is pushed.
- `flutter build web --wasm` succeeds, but wasm runtime behaviour was not
  exercised in a browser.
- No runtime error reporting exists for deployed visitors.
- The 45 MB `build/web` output (mostly CanvasKit) is unchanged; hosting/CDN
  strategy is outside this pass.

## Verify locally

```bash
dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test --exclude-tags golden
flutter test --tags golden
flutter test --coverage
flutter build web
flutter build web --wasm
python3 -c "import xml.etree.ElementTree as ET; ET.parse('web/sitemap.xml')"
```
