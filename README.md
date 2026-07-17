# haxe-ipod

A research port of the [iPod Classic web clone](/data/v0-ipod) (React 19 / Next.js 15) to
**Haxe** — same interaction quality, web-first, from a platform-agnostic core that compiles
unchanged to `js`, `interp`, and HashLink.

The experiment: how far does Haxe's compile-everywhere story carry a real, quality-obsessed UI?
The core (state machine, wheel quantizer, mm-derived geometry, OKLCH color math, marquee
timelines, GIF encoding) is pure Haxe proven on three backends; the web shell is a thin DOM
renderer over `js.html` externs with zero runtime dependencies.

## Status
Spec-driven via [OpenSpec](openspec/AGENTS.md). Active change proposals:

1. [`add-ipod-core-and-web-shell`](openspec/changes/add-ipod-core-and-web-shell/proposal.md) —
   toolchain, core model/reducer, iPod OS, click wheel, theming, persistence, web shell.
2. [`add-canvas-export-pipeline`](openspec/changes/add-canvas-export-pipeline/proposal.md) —
   PNG/GIF/MP4 export via a state-driven canvas renderer and a pure-Haxe GIF encoder.

Implementation has not started; proposals await approval. Read
[`openspec/project.md`](openspec/project.md) for conventions and the reference-measurement
ground rules.

## Toolchain (planned)
- Haxe 4.3.7 (pinned), project-local haxelib, `.hxml` builds + Makefile
- utest (core, 3-target matrix) · Playwright (web E2E)
- Reference implementation at `/data/v0-ipod` — read-only source of parity truth
