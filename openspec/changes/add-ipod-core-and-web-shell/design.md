# Design: iPod Core and Web Shell in Haxe

## Context
The reference app's real architecture (measured from source, not its stale `docs/ARCHITECTURE.md`):

- Canonical state = `IpodWorkbenchModel` + pure reducer + `normalizeModel`
  (`/data/v0-ipod/packages/lib/ipod-state/model.ts`, `update.ts`). An XState machine
  (`packages/lib/xstate/central-machine.ts`) re-implements the same actions as a store — it is
  redundant for the port. **Port the reducer, not the machine.**
- Wheel→action mapping lives in `packages/components/ipod/hooks/use-ipod-click-wheel-controls.ts`
  and `controls/ipod-click-wheel.tsx` — this is the authoritative "feel" source.
- Device chrome is DOM/CSS, all dimensions derived from `IPOD_CLASSIC_MM` via
  `machinedGeometry(shellHeightPx)` (`packages/lib/ipod-classic-presets.ts`).
- Playback is simulated: `isPlaying` boolean + 1 s `TICK` advancing `currentTime`. No audio
  decode. The only real audio is `/click.mp3` and a synthesized 25 ms center-click.

## Goals / Non-Goals
- **Goal:** interaction parity with the original's flat/focus/preview/ascii modes at the numbers
  captured in the spec deltas; core compiling and passing identical tests on 3 targets.
- **Goal:** smaller, more legible codebase than the original — target ≤ 8k LOC for this change.
- **Non-goal (this change):** 3D, portfolio, panels/⌘K, PWA, export, real audio playback.
  Real playback is a candidate *future* Haxe-advantage change (core decoder targets), not now.

## Decisions

### D1 — Haxe 4.3.x, no UI framework
Pin Haxe 4.3.7. Web shell uses `js.html.*` externs directly. The UI has 2 screens and a toolbox;
a retained-DOM renderer with targeted updates from ViewModel diffs is sufficient (KISS). No
coconut/tink/react-style dependency: the experiment is about Haxe itself, and every dependency
dilutes the compile-everywhere claim. Rationale: full VDOM buys nothing at this widget count.

### D2 — Core/shell boundary as compiler-enforced ports
`src/core` defines interfaces `Clock`, `Storage`, `AudioFx`; `src/web` implements them
(`requestAnimationFrame`/`Date`, `localStorage`, WebAudio). `src/core` contains no `#if js` and
no `js.*` imports — enforced by compiling `core.hxml` to interp/hl in CI, where any leak is a
compile error. This *is* the research result: the same bytes proving out on 3 backends.

### D3 — Unidirectional loop, data-oriented
`Intent` (enum ADT) → `reduce(model, intent): WorkbenchModel` (pure, total, exhaustive switch)
→ `derive(model): ViewModel` → `render(viewModel)`. Model is immutable; every reducer branch
returns a normalized copy (clamps mirrored from `normalizeModel`). Side effects (sound, storage,
tick timers) live in the shell, keyed off intent/effect descriptors returned alongside the model
— never inside the reducer.

### D4 — Geometry and color math ported to core, verified by golden tests
`machinedGeometry`, the mm constants, OKLCH conversion, CIEDE2000, and the grey-family palette
generator are pure math → they live in core and run on all targets. Golden tests pin their
outputs against values sampled from the reference implementation (e.g. shell 580 px ⇒ wheel
Ø ≈ 212.9 px), so drift from the original is a test failure, not an opinion.

### D5 — Simulated playback retained
Keep the boolean + 1 s tick model, including wrap at `duration + 1`. Parity first; real audio
is a separate proposal.

### D6 — Fonts
Match the original: Helvetica Neue → Helvetica → Arial for screen/wheel text (no bundled font
files). A Chicago/Podium bitmap-font pass is a possible future authenticity change; out of scope.

### D7 — Build & repo layout
```
build/core-interp.hxml  build/core-node.hxml  build/core-hl.hxml  build/web.hxml
Makefile                # bootstrap, build, test, validate targets
src/core/ipod/          # model, intents, reducer, os, wheel, geometry, color, marquee, battery
src/web/                # Main.hx, dom renderer, input, audio, storage, toolbox
www/                    # index.html, style.css, assets (click.mp3, default artwork)
test/core/              # utest suites (run on 3 targets)
test/e2e/               # Playwright specs
```
`make validate` = compile all targets + core tests ×3 + web build + Playwright + lint. Binary
truth: no task in `tasks.md` is checked without this green.

## Risks / Trade-offs
- **CSS fidelity** is hand-verified: the layered shadows/gradients (chamfer, sheen, glass
  overlay) must be transcribed from the reference's vanilla-extract themes; mitigate with
  side-by-side screenshot comparison during review and a Playwright screenshot spec.
- **haxelib ecosystem drift**: pin exact lib versions; only `utest` + `hashlink` runtime needed.
- **Haxe 5 preview**: stay on 4.3.x; avoid APIs deprecated in the 5.0 preview so a later
  migration change is mechanical.

## References (measure here, do not guess)
- Wheel: `/data/v0-ipod/packages/components/ipod/controls/ipod-click-wheel.tsx`
- Wheel→intent: `/data/v0-ipod/packages/components/ipod/hooks/use-ipod-click-wheel-controls.ts`
- Model/reducer/normalize: `/data/v0-ipod/packages/lib/ipod-state/{model,update}.ts`
- Effects (sounds, battery): `/data/v0-ipod/packages/lib/ipod-state/effects.ts`
- Geometry/presets: `/data/v0-ipod/packages/lib/ipod-classic-presets.ts`
- Marquee: `/data/v0-ipod/packages/lib/marquee.ts`
- Storage: `/data/v0-ipod/packages/lib/ipod-state/storage.ts`
- Color: `/data/v0-ipod/packages/lib/color-manifest.ts`, `design-system.ts`
