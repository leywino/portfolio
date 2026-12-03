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
| 1 | Content error handling + shared repository + model move | `0435aeb` | `ContentLoadException` with three failure kinds; projects page error panel is reachable; model in `lib/model/`; shared cache |
| 2 | CI workflow | `aba1f02` | 12-step workflow, golden failure and coverage artifacts, golden test tag |
| 3 | Web metadata | `4ca6e9a` | canonical/OG/Twitter metadata, 1200×630 preview, robots, sitemap, metadata tests, sitemap validation step |
| 4 | Logic coverage | `ac1847a` | `string_ex`, `contact_viewmodel`, `datetime_ex` tests; scheme-less URLs rejected |
| 5 | Cleanup | `8cc7271` | removed `logger`, `path_ex.dart`, `AboutViewModel`; real package description |
| 6 | Goldens | `88fe38d` | 7 new baselines (desktop + phone for four pages) |
| 7 | Copy consistency | `ec8b192` | projects intro no longer names Groovy/TorrentSearch, which the grid does not show |
| 8 | Documentation | `1e8a175` | README, `docs/portfolio-audit.md` and this record updated with verified numbers |
| 9 | Unused model fields | `e76f2f9` | five never-rendered fields removed; unknown JSON keys stay ignored |
| 10 | Failed-reload facets | `3467fba` | categories and selection cleared with the list on error |
| 11 | Origin helper + no-JS fallback | `8a9c9fc` | one command sets the origin in all four files; `<noscript>` contact details |
| 12 | Comment trim | `f039138` | 339 comment lines removed across 37 files, plus a dead sample block |
| 13 | Docs refresh | `74b57a3` | final measurements and remaining items |

Post-pass follow-ups on `main`: `2107045` restores the format gate, `ada2867`
renders every project as a full-width feature card (removing the mixed
lead-card/grid layout), `a17cfe4` refreshes the affected mobile golden,
`644af53` fixes history-based navigation, ink clipping, mobile intro spacing
and the featured-work semantics label, and `b1f88fa` makes the deployment URL
subpath-aware for the GitHub Pages project site. The origin helper now accepts a
path (dropping a trailing slash), and `https://leywino.github.io/portfolio`
replaced the placeholder in all four files. Follow-ups `c6a4c75` and `e463abd`
add runtime error reporting hooks plus tests, and `6c33c01` re-enables the CI
triggers and gates deployment on a successful CI run.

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
13. **Broken browser history** — route changes used `replaceNamed`, so the back
    button skipped visited pages; `pushNamed` is used instead.
14. **Ink splash outside the button** — the `Material`/`InkWell` wrapped the
    decorated container, so the ripple painted over the border and shadow; the
    material now sits inside the clipped decoration.
15. **Inconsistent mobile intro spacing** — the intro used `96` px top padding
    on phones while every other section uses `120`; both now match.
16. **Incomplete project semantics** — the featured work card exposed only its
    title; the label now includes the subtitle, category, platform and
    technology tags.
17. **Subpath deployment** — GitHub Pages serves this project from `/portfolio/`,
    but the origin helper rejected any path, so metadata could not match the
    host. `normalizeOrigin` now preserves a subpath, drops a trailing slash, and
    still rejects queries and fragments; all metadata uses
    `https://leywino.github.io/portfolio`.

## Additional issues discovered

- The projects header runs a continuous, visibility-gated animation. It is
  intentional (scroll affordance) and reduced-motion aware, but it makes
  `pumpAndSettle` unusable on that page; the golden helper pumps a fixed frame.
- Five `ProjectItemData` fields were parsed and round-tripped but read by no
  widget. They are gone from the model now, and the content JSON keeps them
  harmlessly because unknown keys are ignored.
- GitHub Pages serves this app from a project subpath and has no SPA rewrite.
  The live root returns 200 but `https://leywino.github.io/portfolio/projects`
  returns GitHub's 404 page (checked 2026-12-03). The deploy workflow publishes
  no `404.html`, so every sitemap URL except `/` fails on direct visit, refresh
  or share.
- `lib/ui/views/wrapper.dart` gained an `ExcludeSemantics` fix (`245358a`) so
  screen readers cannot read the page under the full-screen menu. It has no
  dedicated regression test yet.

## Measurements

| Metric | Before | After (at `b1f88fa`) |
| --- | --- | --- |
| Tests | 121 | 185 (176 logic/widget + 9 golden) |
| Golden tests | 1 | 9 |
| Coverage (lines) | 87.7% | 88.49% (3345/3780) |
| `project_repository.dart` | 60.6% | 100% |
| `string_ex.dart` | 22.7% | 100% |
| `contact_viewmodel.dart` | 71.4% | 100% |
| `datetime_ex.dart` | 0% | 100% |
| `path_ex.dart` | 0% | removed (unused) |
| `main.dart.js` | 2.98 MB / 888 KB gzip | 2.97 MB / 884 KB gzip |

Formatting, analysis, both web builds and XML validation all pass. The JS
payload did not change meaningfully; the new CSS-free SEO files and the
preview image are static assets.

## CI details

`.github/workflows/ci.yml`: `permissions: contents: read`; concurrency
cancel-in progress; pinned Flutter `3.50.0` with action caching; steps for
`pub get`, format check, `flutter analyze`, sitemap XML validation, logic tests
with coverage, tagged golden tests, artifact upload on golden failure, coverage
artifact, `flutter build web` and `flutter build web --wasm`. No secrets or
private services are referenced.

`ci.yml` now runs on every push to `main` and every pull request targeting it
(restored in `6c33c01`). `.github/workflows/deploy.yml` triggers on completion
of the CI workflow and its job is skipped unless the run succeeded, so format,
analyze, test or build failures cannot publish. It builds
`flutter build web --wasm --release --base-href "/portfolio/"`, adds
`.nojekyll` and publishes. It still does not copy an SPA fallback.

## Completed since the audit

- **CI gates and deploy gating** — `6c33c01` restored push/pull-request
  triggers on `ci.yml` and made `deploy.yml` run only after a successful CI
  result.
- **Deep-link routing on GitHub Pages** — `c7495b4` made `deploy.yml` copy
  `build/web/index.html` to `build/web/404.html` before upload, so direct
  requests to the five sitemap routes boot the app shell instead of GitHub's
  404 page. Verified locally that the workflow step exists; the live site needs
  the next push to pick it up.
- **Runtime error hooks** — `c6a4c75` wires `runZonedGuarded`,
  `FlutterError.onError` and `PlatformDispatcher.onError`; `e463abd` covers
  them with tests.
- **Menu semantics** — `245358a` applies `ExcludeSemantics` to the page behind
  the full-screen menu in `lib/ui/views/wrapper.dart`, so screen readers no
  longer reach the covered content. Verified with `flutter analyze` and the
  full 186-test suite; there is no dedicated regression test yet.

## Remaining limitations

- `main` is 21 commits ahead of `origin/main` (still at `7fd25ac`), so the CI
  trigger and deployment fixes have not run on GitHub Actions yet.
- The live deployment still serves the earlier `https://portfolio.example.com`
  metadata and has no `404.html`; it needs a push and redeploy.
- Golden baselines were generated on Linux; a different Skia version on another
  OS may shift antialiasing.
- `flutter build web --wasm` succeeds, but wasm runtime behaviour was not
  exercised in a browser.
- `_reportError` still only calls `debugPrint`; no remote service is wired, so
  deployed visitors do not report runtime failures anywhere.
- The 45 MB `build/web` output (mostly CanvasKit) is unchanged; hosting/CDN
  strategy is outside this pass.

## Next highest-priority improvement

**P0 — push and redeploy.** The repository now contains the CI gates, the
subpath origin, the runtime error hooks and the `404.html` fallback, but
`origin/main` is still at `7fd25ac`. Pushing `main` triggers CI; a successful
run then deploys. Verify with
`curl -I https://leywino.github.io/portfolio/projects` and confirm the served
metadata uses `https://leywino.github.io/portfolio`.

After that, the highest-value item is wiring a real error sink into
`_reportError` (for example Sentry or a lightweight endpoint), since the hooks
currently report to nothing.

## Verify locally

```bash
dart format --output=none --set-exit-if-changed lib test
dart analyze
flutter test --exclude-tags golden
flutter test --tags golden
flutter test --coverage
flutter build web
flutter build web --wasm --release --base-href "/portfolio/"
python3 -c "import xml.etree.ElementTree as ET; ET.parse('web/sitemap.xml')"
```

## Final state

- Branch: `main`, 21 commits ahead of `origin/main` (`7fd25ac`)
- HEAD: this commit (`docs: update progress log with final state`, 2026-12-03)
- Commits: 97
- Working tree after this commit: clean.
- Verification (2026-12-03): `flutter analyze` no issues; `flutter test` 186 tests pass (177 logic/widget + 9 golden).
- Live check 2026-12-03 (earlier state): root 200; `/portfolio/projects` 404; live metadata still uses `https://portfolio.example.com`. Both are fixed in the repository and need the next push to deploy.

## Final commit history

`git log --oneline` at the previous HEAD (`245358a`):

```text
245358a fix(a11y): hide background page from semantics behind the menu
95dc434 docs: update progress log with final state
c7495b4 fix: add 404.html for GitHub Pages deep link routing
6c33c01 ci: enable triggers and gate deploy on CI success
e463abd test: add coverage for main.dart error reporting
c6a4c75 feat: add runtime error reporting hooks for deployed visitors
b1f88fa fix: support subpath deployment for GitHub Pages
644af53 fix(ui): polish navigation, button ink and accessibility
a17cfe4 test: update golden files for full-width project cards
ada2867 fix(projects): render all projects as consistent full-width cards
2107045 refactor: fix dart format in 4 files (CI gate)
c6a297a chore: remove unused spacedDivider constant
572ffb1 fix(a11y): respect text scaling in page_header.dart
0a69343 refactor: consolidate 18 duplicate view variant files
b6345c3 feat: add MaterialApp title for browser tab metadata
4ef00eb test: regenerate golden files after projects refactor
ddfe1ea fix(tests): resolve 3 failing widget tests
48ab12a refactor(projects): render all projects as full-width feature cards
1070ac2 chore: ignore golden test failure artifacts and update dependencies
af0dcd2 fix(ui): make app bar fully transparent on scroll
7fd25ac fix(deploy): set base-href to /portfolio/ after repo rename
fbaa76d ci: add github pages deployment workflow
c8ee09f chore: remove led_zeppelin asset and update test fixtures
db508be feat(ui): enhance scroll reveals, menu, and navigation
a5c1ddc chore: remove unused Led Zeppelin image assets
743bf14 fix(ui): reveal headings in place instead of sliding them up
74b57a3 docs: update the audit for the follow-up pass
f039138 style: trim over-written code comments
8a9c9fc feat(web): add an origin helper and a no-JS fallback
3467fba fix(projects): clear filter facets when a reload fails
e76f2f9 refactor(model): drop project fields the UI never read
1e8a175 docs: record the quality pass and current verified state
ec8b192 fix(copy): name only the projects the grid actually shows
88fe38d test(golden): add responsive baselines for every page
8cc7271 chore: drop unused dependency, dead path extension and empty view model
ac1847a test: cover launch, clipboard and date logic
4ca6e9a feat(web): complete search and social metadata
aba1f02 ci: add flutter verification workflow
0435aeb fix(projects): surface content load failures and share typed repositories
1040703 test(golden): refresh home golden after copy update
df24a66 test(experience): cover loading, empty and error states
786b4fe refactor: share status panel and cache experience entries
837eda0 fix(experience): surface load failures and keep the CTA visible
fe895f5 feat(experience): add experience timeline data, repository, model, and UI views
d8ffdf7 chore(release): remove unreferenced coming soon screen
5ce7abb test(release): finalize portfolio quality assurance
d3364c5 chore(web): harden Flutter web production readiness
3e0f517 a11y(ui): improve responsive and accessible interactions
bc0041e perf(flutter): optimize rendering and image performance
fdaacf2 fix(animation): harden motion and widget lifecycles
9b89114 refactor(navigation): harden routing and interaction behavior
0e663e4 feat(contact): polish contact experience and footer
fa47b92 fix(projects): expand card height for large text
3cb8cdb feat(projects): improve project discovery and case studies
72a3b85 feat(content): refine about and experience pages
8cb1100 feat(home): build complete editorial landing experience
dc05a01 refactor(theme): establish coherent portfolio design system
0c863b3 chore(audit): establish portfolio engineering baseline
c3241b0 feat(ui): add responsive layout helpers and refactor about page UI
9c25eb6 refactor: update MediaQuery usage, improve text measurement, and add accessibility features
23a9dcd feat: update project portfolio data with new entries and metadata
0839088 refactor: replace stackedRouter with PortfolioNavigation and optimize navigation logic
29a54fa feat(ui): refresh theme palette to warm obsidian/gold, update project colors, add new strings and tests
df5401d feat: refactor project repository with asset bundle support and add comprehensive tests
a8cd918 feat(ui): add constrained box extension, improve layout responsiveness, and optimize image preloading
c8e5921 feat(contact): implement responsive contact page with social media integration and clipboard copy functionality
a72e39f feat(experience): add experience timeline model, constants, and UI components
1dae91d refactor: replace Key? key with super.key across UI components and restructure project item layout
8b7da29 feat(ui): add About page content with responsive layout and new strings
9ae38e6 feat(ui): add project detail dialog with gallery and actions
0044f9b refactor: replace print statements with log calls and remove unused deviceType variable
6923c3a refactor: migrate views to stateless widgets and inject viewmodels
edf0101 feat: add projects portfolio view with data source and UI components
ded4c96 chore: update dependencies to latest versions
f049b9b build: migrate imports from flutter to material_ui package
d168b13 feat: add `PageHeader` and starting with project brief view
3067007 fix: `ComingSoon` and add the pages to menu
3abafd7 feat: add `ComingSoon` to the new pages
7185bc1 feat: add initial about, experience and contact sections
74c961a feat: add coming soon page
4a6f1c0 fix: correct adaptive() tablet detection logic
83a9b3f style: custom button & menu icon tweak
6692a90 style: responsive tweak in footer
c323dc5 feat: footer optimized for tablet, mobile
5a0d00c feat: footer desktop initial version done
894258c feat: add led zeppelin album art & add new footer section
0686a93 feat: add intro_tools & improve responsive
40f2db9 style: add favicon
e1d5f63 feat: add about me & logo
4348d17 chore: formatting
980d98c fix dispose for introduction page
f3ccba1 add functionality to know more button
f8e67a2 add responsiveness for introduction page
3e4e7c0 add animated menu
b9d009d basic home page done for desktop
79920e8 first commit
```
