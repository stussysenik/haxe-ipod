# Change: Add iPod Core and Web Shell (Haxe Port Foundation)

## Why
This repo is a research port of the iPod Classic web clone at `/data/v0-ipod` (React 19 / Next.js 15,
~34k LOC) to Haxe. The thesis: a single data-oriented Haxe core — menu state machine, wheel input
interpretation, geometry derivation, color math — can compile untouched to every Haxe target while a
thin web-first DOM shell reproduces the original's interaction quality. The original's architecture
makes this unusually clean: its canonical state is already a pure reducer over an immutable model
(`packages/lib/ipod-state/`), its device chrome is DOM/CSS derived from millimeter engineering data,
and its "playback" is a simulated 1 s tick — no audio decoding to port.

## What Changes
- Bootstrap the Haxe toolchain (Haxe 4.3.x pinned, project-local haxelib, `.hxml` builds, Makefile).
- Add `src/core/`: the platform-agnostic model — `WorkbenchModel` (metadata / playback /
  presentation / interaction slices), intent enum + pure reducer with normalization clamps, the
  iPod OS navigation machine, wheel-angle → tick quantizer, `machinedGeometry` mm→px derivation,
  hardware presets, OKLCH/CIEDE2000 color math, grey/Apple palettes, marquee timeline math, and
  battery simulation. Zero platform imports; compiles on `interp`, node-`js`, and `hl`.
- Add `src/web/`: DOM renderer (retained DOM, targeted updates from an immutable ViewModel),
  click-wheel pointer interaction, click sound + synthesized mechanical center click (Web Audio),
  inline metadata editors, color toolbox, view modes (flat / focus / preview / ascii),
  localStorage snapshot persistence.
- Add `utest` core suites run on all three proof targets in CI, plus Playwright E2E for the shell.
- Excluded from this change (future proposals): 3D studio (Three.js), portfolio OS, floating
  panels / command palette, PWA/service worker, and the export pipeline
  (see `add-canvas-export-pipeline`).

## Impact
- Affected specs (all new): `multi-target-core`, `device-geometry`, `click-wheel`, `ipod-os`,
  `theming`, `persistence`
- Affected code (all new): `build/*.hxml`, `Makefile`, `src/core/**`, `src/web/**`,
  `test/core/**`, `test/e2e/**`, `www/` (static shell: `index.html`, CSS, assets)
- Reference implementation for parity measurements: `/data/v0-ipod` (read-only)
