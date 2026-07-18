# Tasks: add-ipod-core-and-web-shell

## 1. Toolchain bootstrap
- [x] 1.1 Install Haxe 4.3.7 + HashLink; document exact install steps in `README.md`.
- [x] 1.2 Project-local haxelib (`haxelib newrepo`); install & pin `utest`.
- [x] 1.3 Write `build/*.hxml` (core-interp, core-node, core-hl, web) and `Makefile`
      (`bootstrap`, `build`, `test`, `e2e`, `validate`).
- [x] 1.4 CI-shaped `make validate` runs green on a hello-world core + empty test suite.

## 2. Core model & reducer
- [x] 2.1 Port `WorkbenchModel` slices (metadata/playback/presentation/interaction) as
      immutable typedefs + enums; seed state = Blood Orange "Chamakay" fixture.
- [x] 2.2 Define `Intent` enum covering the reference reducer's action set (menus, seek,
      edit, theming, battery, snapshot, view mode).
- [x] 2.3 Implement `reduce` + `normalize` with the reference clamps; exhaustive switch.
- [x] 2.4 utest: normalization clamp table + golden intent-sequence → state snapshots.

## 3. Geometry & color core
- [x] 3.1 Port `IPOD_CLASSIC_MM` + `machinedGeometry(shellHeightPx)` + the 5 hardware presets.
- [x] 3.2 Port OKLCH conversion, CIEDE2000, grey-family palette generator (6×23), 9 Apple
      finishes, gasket derivation. (Manifest carries 10 authentic finishes; ported all 10.)
- [x] 3.3 utest goldens pinned to values sampled from the reference implementation.

## 4. iPod OS navigation & wheel core
- [x] 4.1 Navigation machine: screens, 9-item menu with modular wrap, interaction models
      (`ipod-os` default, `direct`), edit-mode gating.
- [x] 4.2 Wheel quantizer: angle stream → ±1 ticks at the reference threshold; unit tests
      including wrap-around at ±180°.
- [x] 4.3 Marquee timeline math (pure): offset(t) for loop/reset modes; unit tests.
- [x] 4.4 Battery simulation (manual + solar drain); unit tests.

## 5. Web shell — device & screen
- [ ] 5.1 `www/index.html` + static shell; copy `click.mp3` + default artwork from reference.
- [ ] 5.2 DOM renderer: device chrome (case, bezel, chamfer/sheen overlays), glass overlay,
      status bar + SVG battery, menu screen (split-pane), now-playing screen.
- [ ] 5.3 Fit-to-viewport scaling with portrait width-lock; view modes flat/focus/ascii/preview.
- [ ] 5.4 Marquee renderer driven by core timeline (rAF).

## 6. Web shell — interaction
- [ ] 6.1 Click-wheel pointer handling (capture, atan2, exclusion zones) → wheel quantizer
      → intents; keyboard fallback (arrows/enter/escape).
- [ ] 6.2 Buttons (Menu/Prev/Next/Play/Center) with reference press feel; click.mp3 pool +
      synthesized mechanical center click.
- [ ] 6.3 Inline editors: text, time, duration, track number, rating stars, artwork upload.
- [ ] 6.4 Color toolbox: grey families, Apple finishes, hex input, per-target recent history.

## 7. Persistence
- [x] 7.1 Storage port + localStorage impl; snapshot save/load/reset with validation clamps.
- [x] 7.2 utest for snapshot round-trip + malformed-input rejection (run on all 3 targets
      with an in-memory Storage fake).

## 8. E2E & validation
- [ ] 8.1 Playwright: wheel navigation, menu→now-playing flow, edit mode, seek, battery,
      snapshot persistence across reload, screenshot spec for the device shell.
- [ ] 8.2 Side-by-side visual review vs `/data/v0-ipod` dev server; record deviations.
- [ ] 8.3 `make validate` green (all targets + tests + lint). Record LOC count vs ≤8k target.
- [ ] 8.4 `openspec validate add-ipod-core-and-web-shell --strict --no-interactive` passes.
