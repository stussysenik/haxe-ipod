# Project Context

## Purpose
`haxe-ipod` is a research port of the iPod Classic web clone (`/data/v0-ipod`, React/Next.js) to Haxe.
The experiment: can Haxe's compile-everywhere story deliver the same interaction quality as the
original, from a single codebase, web-first — with a platform-agnostic core that also compiles to
native targets untouched?

Reference implementation: `/data/v0-ipod` (do not modify it; read it for parity details).

## Tech Stack
- Haxe 4.3.x (stable; keep code Haxe-5-preview clean — no APIs flagged for removal)
- Build via `.hxml` files + `haxelib` (project-local `.haxelib/` repo, committed lockfile approach)
- Web target: `js` — DOM/CSS renderer via `js.html` externs (no framework)
- Proof targets for the core: `interp` (eval), `js` (node), `hl` (HashLink) — CI runs core tests on all
- Testing: `utest` (haxelib) for core; Playwright (pnpm, dev-only) for web E2E
- Formatting/lint: `haxe-formatter` + `haxe-checkstyle`

## Project Conventions

### Code Style
- Data-oriented: core state is plain immutable data (enums/ADTs + anonymous structures/typedefs);
  logic is pure functions `(State, Intent) -> State`. No hidden state in objects.
- Pattern matching over conditionals; exhaustive `switch` on enums (no `default` unless justified).
- `final` by default. No `Dynamic` except at FFI/extern boundaries. No `untyped` in `src/core`.
- Conditional compilation (`#if js`) is allowed only in `src/platform/`; `src/core` is target-clean.

### Architecture Patterns
- `src/core/` — platform-agnostic: menu state machine, playback model, wheel input interpretation,
  formatting, theme model. Zero platform imports. This is the compile-everywhere claim.
- `src/platform/` — per-target adapters behind interfaces defined in core
  (`Renderer`, `AudioPort`, `Clock`, `Storage`).
- `src/web/` — the web shell: DOM renderer, Web Audio adapter, pointer/keyboard/touch input,
  export pipeline.
- UI = f(state): renderer consumes an immutable `ViewModel` derived from core state; it never
  mutates core state directly — it dispatches `Intent`s.

### Testing Strategy
- Core: `utest` suites run on `interp`, node-`js`, and `hl` in CI — same tests, three targets.
- Golden tests for the menu state machine (intent sequences → expected state snapshots).
- Web: Playwright E2E for click-wheel interaction, menu navigation, playback, export downloads.
- No success claims without a green run: `make validate` = build all targets + tests + lint.

### Git Workflow
- Trunk-based on `main`; conventional commits (`feat:`, `fix:`, `spec:`).
- OpenSpec proposal approved before implementation; archive changes after deployment.

## Domain Context
- The device is an iPod Classic (6th/7th gen visual language): 320×240 px logical screen,
  click wheel with rotational scroll + 5 buttons (Menu, Prev, Next, Play/Pause, Center).
- "Quality" is defined by the reference implementation's feel: scroll acceleration, menu
  transition timing, marquee behavior, battery simulation, backlight. Parity details live in
  the change proposals' spec deltas — measured from `/data/v0-ipod`, not invented.

## Important Constraints
- Web-first: the `js` target is the product; native targets must compile and pass core tests
  but do not need a shipped UI in phase 1.
- No runtime JS dependencies in the shipped bundle unless a spec delta justifies each one
  (the original ships gifenc/mp4 muxing — port or vendor deliberately).
- Keep the Haxe toolchain reproducible: pin versions in `.haxerc`/`haxelib.json` equivalents;
  document bootstrap in README (nothing is preinstalled on dev machines).

## External Dependencies
- None at runtime (static web app). Dev-time: Haxe compiler, haxelib packages, Node (Playwright).

## Session Resource Budget (hard rule)
- **Ceiling: 200k tokens per working session.** This is a hard cap, not a target. A single
  over-long session on 2026-07-18 burned ~500k tokens finishing the web shell — good output,
  wrong economics. Do not repeat that.
- **Track burn continuously.** Roughly checkpoint every ~50k. When you cross ~150k, stop taking
  on new scope: land what compiles, update `tasks.md` + README status, commit, and hand off.
- **Prefer resumable checkpoints over heroic finishes.** A green `make validate` + an honest
  `tasks.md` + a WIP commit is a better session end than one more feature that blows the budget.
- **Delegate wide reads.** Broad codebase sweeps go to Explore/Task subagents so the main context
  stays lean; read only the lines you're about to change.
- If the work genuinely needs more than 200k, split it across sessions along `tasks.md` phase
  boundaries rather than running one session hot.

## Progress Snapshot (updated 2026-07-18)
Ground truth from `make validate` + `make e2e` on 2026-07-18:
- **Core (phases 1–4, 7): DONE.** 302 assertions green on interp / node / hl; lint clean; 3600 LOC.
- **Web shell (phases 5, 6): implemented, mostly proven.** Device chrome, screens, scaling,
  marquee, click-wheel + keyboard, buttons + audio, color toolbox, and most inline editors work.
- **E2E: 8 passing, 1 failing.** The failing test is `edit mode: rating, track, and timecode
  editors` (`test/e2e/shell.spec.ts:72`) — the elapsed-timecode contenteditable commit does not
  land `1:00` before assertion. This is the single known-open item; see README "Resume here".
- **openspec strict validate not re-run** this session: the npm `openspec` package is a 0.0.0
  stub with no CLI in this environment. Deltas are structurally unchanged since commit 50c0457,
  which validated 2/2 strict.
