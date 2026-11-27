# Portfolio engineering audit

Baseline captured before the 2026 design and performance overhaul.

## Repository state

- Branch history (latest first): `c3241b0` responsive layout helpers / about page,
  `9c25eb6` MediaQuery and accessibility refactor, `23a9dcd` project data,
  `0839088` router replacement, `29a54fa` palette refresh.
- Working tree was clean (`git status --short` and `git diff --stat` empty).
- `flutter pub get`: success. Two dependencies are discontinued upstream and ten
  have newer incompatible majors; none block the current SDK.
- `dart format --set-exit-if-changed lib test`: 114 files, unchanged.
- `dart analyze`: no issues.
- `flutter test`: 66 tests passed.
- `flutter build web`: success. Wasm dry run passed.
- `flutter build web --wasm`: success.

## Architecture

Stacked MVVM with generated router and locator.

- `lib/main.dart` installs path URL strategy and runs `MaterialApp.router`.
- `lib/app/app.dart` declares the routes: home, projects, about, experience,
  contact, unknown with a redirect for unmatched paths.
- `lib/ui/views/wrapper.dart` owns the app bar, menu, loading wipe, navigation
  lock and route swap. `PortfolioNavigation` exposes the same navigation to
  descendants.
- Each page is a Stacked view model plus `ScreenTypeLayout` mobile/tablet/desktop
  builder. Home, About, Experience, Contact and Projects share the same shell.
- Project content lives in `assets/data/projects.json` and is loaded by
  `ProjectRepository`; one model (`ProjectItemData`) drives cards and dialogs.

## Design system

- Palette: warm obsidian ground, three surface levels, warm off-white ink, gold
  primary accent, sage secondary, coral editorial accent.
- Typography is JetBrains Mono only, with viewport-derived sizes in several
  places and no consistent line-height or letter-spacing scale.
- Spacing is a numeric scale (`s4`…`s400`) plus named vertical spacers; page
  padding values differ per view.
- Surface hierarchy exists (`kGround`, `kSurface`, `kSurfaceElevated`,
  `kSurfaceHover`) but cards reuse one rounded-panel shape.
- The theme is rebuilt on every `context.theme()` call, including a recursive
  `Theme.of(this)` read.

## Findings

### Correctness and lifecycle

1. Home hero uses a full-viewport `minHeight` and a large fixed gap, pushing
   identity, actions and proof apart on short or landscape viewports.
2. About section mixes centred and start-aligned content on non-desktop widths.
3. The menu stores absolute global Y positions and compares them with pointer
   coordinates, so hover is wrong after insets, safe areas or resizes.
4. The footer delays its text animation with an untracked `Future.delayed` and
   rebuilds five slider widgets on every animation tick.
5. Project dialog screenshots are static; there is no selectable gallery.
6. Project card icon actions are roughly 28 px, below the 44 px touch target.
7. The logo is a `GestureDetector`, not reachable by keyboard.
8. `kInkSubtle` (#7C7468) is about 3.3:1 on `kGround`, below AA for small text.

### Performance

1. `ThemeData` is reconstructed for each `context.theme()` call.
2. Footer slider list and project card decorations are rebuilt per tick.
3. Several large images are decoded without cache dimensions.
4. Entrance controllers are created per section; most are one-shot but lack a
   single shared reduced-motion policy.
5. No repaint boundaries around independently animated footer/menu subtrees.

### Web

- Path URL strategy is active; the host must rewrite unknown paths to
  `index.html` (documented in `web/README.md` if absent).
- Loading splash is already themed and removes itself on first frame.
- No `dart:html`, `dart:js` or `dart:io` imports in `lib`.
- No canonical domain is configured, so none will be invented.
- No social share image asset exists yet.

### Dead code

- `lib/ui/views/coming_soon.dart` is not referenced anywhere in `lib` or
  `test`; removal will be considered in the final cleanup phase.
- Legacy color aliases and unused strings will be audited in the final phase,
  not removed speculatively.

## Guardrails for this overhaul

- Preserve Stacked, the generated router and the single-flight navigation lock.
- Preserve all profile, experience and project facts.
- Reuse the existing project JSON rather than duplicating content.
- Keep the palette identity; raise contrast instead of replacing the visual
  language.
- One local commit per phase, explicit file staging, no remote operations.
