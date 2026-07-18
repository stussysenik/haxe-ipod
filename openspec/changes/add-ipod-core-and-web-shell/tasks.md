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
- [x] 5.1 `www/index.html` + static shell; copy `click.mp3` + default artwork from reference.
- [x] 5.2 DOM renderer: device chrome (case, bezel, chamfer/sheen overlays), glass overlay,
      status bar + SVG battery, menu screen (split-pane), now-playing screen.
- [x] 5.3 Fit-to-viewport scaling with portrait width-lock; view modes flat/focus/ascii/preview.
- [x] 5.4 Marquee renderer driven by core timeline (rAF).

## 6. Web shell — interaction
- [x] 6.1 Click-wheel pointer handling (capture, atan2, exclusion zones) → wheel quantizer
      → intents; keyboard fallback (arrows/enter/escape).
- [x] 6.2 Buttons (Menu/Prev/Next/Play/Center) with reference press feel; click.mp3 pool +
      synthesized mechanical center click.
- [ ] 6.3 Inline editors: text, time, duration, track number, rating stars, artwork upload.
      **Partial:** text / artwork / rating stars / track-number editors work; the elapsed-timecode
      contenteditable commit is flaky (see 8.1). Finish + green the E2E test to close this.
- [x] 6.4 Color toolbox: grey families, Apple finishes, hex input, per-target recent history.

## 7. Persistence
- [x] 7.1 Storage port + localStorage impl; snapshot save/load/reset with validation clamps.
- [x] 7.2 utest for snapshot round-trip + malformed-input rejection (run on all 3 targets
      with an in-memory Storage fake).

## 8. E2E & validation
- [ ] 8.1 Playwright: wheel navigation, menu→now-playing flow, edit mode, seek, battery,
      snapshot persistence across reload, screenshot spec for the device shell.
      **8/9 green** as of 2026-07-18; the one failing case is `edit mode: rating, track, and
      timecode editors` (elapsed-timecode commit). Fix ties to task 6.3.
- [ ] 8.2 Side-by-side visual review vs `/data/v0-ipod` dev server; record deviations.
      Now-Playing confirmed 1:1 during the session; formal deviation log not recorded yet.
- [x] 8.3 `make validate` green (all targets + tests + lint). LOC: 3600 (≤8k target). ✔ 2026-07-18.
- [ ] 8.4 `openspec validate add-ipod-core-and-web-shell --strict --no-interactive` passes.
      Could not re-run: npm `openspec` is a 0.0.0 stub with no CLI here. Was 2/2 strict at commit
      50c0457 and deltas are structurally unchanged since. Re-verify with a real openspec CLI.

---
## Handoff (2026-07-18)
**Session budget note:** this change is ~85% done. Core (1–4, 7) fully proven; web shell (5, 6)
implemented. Remaining work is small and bounded — do it in one focused session under the 200k cap
(see `project.md` → Session Resource Budget).

**Resume here (in order):**
1. Fix the flaky elapsed-timecode contenteditable commit → green `test/e2e/shell.spec.ts:72`
   (`src/web/Renderer.hx` `editableTime`/`onCommit`; likely a focus/clear-before-type race).
2. `make e2e` → 9/9. Then `make validate` → green. Flip 6.3 / 8.1 to `[x]`.
3. Record the 8.2 deviation log vs `/data/v0-ipod`.
4. Re-run 8.4 strict validation with a working openspec CLI, then archive the change.
