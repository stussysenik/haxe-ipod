# haxe-ipod

A research port of the [iPod Classic web clone](/data/v0-ipod) (React 19 / Next.js 15) to
**Haxe** — same interaction quality, web-first, from a platform-agnostic core that compiles
unchanged to `js`, `interp`, and HashLink.

The experiment: how far does Haxe's compile-everywhere story carry a real, quality-obsessed UI?
The core (state machine, wheel quantizer, mm-derived geometry, OKLCH color math, marquee
timelines, GIF encoding) is pure Haxe proven on three backends; the web shell is a thin DOM
renderer over `js.html` externs with zero runtime dependencies.

## Status

Spec-driven via [OpenSpec](openspec/AGENTS.md). **~85% through the first change proposal.**

**Ground truth (verified 2026-07-18 via `make validate` + `make e2e`):**

| Area | State | Proof |
|------|-------|-------|
| Toolchain (phase 1) | ✅ done | `make bootstrap` idempotent, sudo-free |
| Core model, geometry, color, OS, wheel, marquee, battery, persistence (2–4, 7) | ✅ done | **302 assertions green on interp / node / hl**; lint clean; 3600 LOC |
| Web shell — device & screens (phase 5) | ✅ done | E2E device/screen/ascii/persistence specs pass |
| Web shell — interaction (phase 6) | 🟡 ~90% | wheel + keyboard + buttons + audio + color toolbox + most inline editors work |
| E2E & validation (phase 8) | 🟡 8/9 | `make validate` green; **8 of 9 Playwright tests pass** |

**Known-open (the one thing left before this change is done):**
The Playwright test `edit mode: rating, track, and timecode editors`
(`test/e2e/shell.spec.ts:72`) fails — the elapsed-timecode `contenteditable` field doesn't commit
`1:00` before assertion (a focus/clear-before-type race in `src/web/Renderer.hx` `editableTime`).
Everything else in that test (rating stars, track number) passes. Full resume checklist lives in
[`tasks.md` → Handoff](openspec/changes/add-ipod-core-and-web-shell/tasks.md).

**Active change proposals:**

1. [`add-ipod-core-and-web-shell`](openspec/changes/add-ipod-core-and-web-shell/proposal.md) —
   toolchain, core model/reducer, iPod OS, click wheel, theming, persistence, web shell. **In progress.**
2. [`add-canvas-export-pipeline`](openspec/changes/add-canvas-export-pipeline/proposal.md) —
   PNG/GIF/MP4 export via a state-driven canvas renderer and a pure-Haxe GIF encoder. **Not started.**

Read [`openspec/project.md`](openspec/project.md) for conventions, the reference-measurement ground
rules, and the **200k-token-per-session budget cap** (a hard rule after one session overran to ~500k).

## Toolchain
Pinned and installed **project-locally** — nothing touches your system, no `sudo`:

| Component | Version | Notes |
|-----------|---------|-------|
| Haxe      | 4.3.7   | prebuilt linux64 tarball → `.toolchain/haxe-4.3.7/` |
| Neko      | 2.4.1   | runtime `haxelib` depends on → `.toolchain/neko/` |
| HashLink  | 1.14    | built from source (no prebuilt Linux binary) → `.toolchain/hashlink/` |
| utest     | 1.13.2  | core test framework (3-target matrix) |
| formatter | 1.18.0  | `haxe-formatter` |
| checkstyle| 2.9.0   | `haxe-checkstyle` |

### Bootstrap (one command)
Requires `curl`, `tar`, `make`, and a C compiler (`cc`/`gcc`) for the HashLink build.

```bash
make bootstrap        # downloads + builds the toolchain into .toolchain/ and .haxelib/
```

Bootstrap is idempotent and sudo-free; see [`scripts/bootstrap.sh`](scripts/bootstrap.sh) for
exact pins. To use the toolchain in your own shell, `source scripts/env.sh` (the Makefile sets
these vars itself, so `make` targets need no sourcing).

### Build, test, validate
```bash
make build       # compile core (node + hl) + the web JS bundle
make test        # run the core utest suite on all three targets: interp, node, hl
make validate    # binary-truth gate: build + test (×3 targets) + lint + LOC report
make lint        # haxe-checkstyle over src/
make fmt         # haxe-formatter over src/ + test/
make help        # list all targets
```

`make validate` is the no-success-without-proof gate: identical core sources pass the same
suite on interp / node / HashLink, the web bundle compiles, and lint is clean.

- Reference implementation at `/data/v0-ipod` — read-only source of parity truth.
