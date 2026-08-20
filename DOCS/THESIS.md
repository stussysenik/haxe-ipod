# haxe-ipod — Thesis

The single live source of truth. Read this first, every session. Everything below is stated as
what is true now and updated in place; history lives in git and `tasks/session.log`.

---

## What this is

A rebuild of `/Users/s3nik/Desktop/v0-ipod` — an iPod Classic web clone, React 19 / Next.js 15,
247 commits, 54 living OpenSpec capabilities, ~34k LOC — in **Haxe**, at the same maturity and
completeness, from a platform-agnostic core that compiles unchanged to `js`, `interp`, and
HashLink.

The reference is not an inspiration. It is the specification, and it is read-only.

## Why — two loss functions

**L1 — Fidelity.** Held beside the reference at the same viewport, the difference must be
invisible to a user and defensible to an engineer. Scored in `DOCS/PARITY.md`: one row per
capability the reference earned, `GREEN` only when a probe printed exit 0.

**L2 — Substrate.** Every friction met on the way to L1 is a row in `DOCS/SUBSTRATE.md`, and
that ledger is the deliverable to `/Users/s3nik/Desktop/valoric`. Valoric's claim is that both
greenfield and brownfield projects are workable inside it; this repo is the brownfield half of
that test — an existing Haxe tree extended against an existing reference, never restarted.

**The two are not in tension.** L2 is a byproduct of doing L1 honestly. A session that ships
fidelity and records no substrate finding has thrown away half its output. A session that
theorizes about ecosystems without landing a fidelity unit has produced nothing.

## The bar

- **Not "a Haxe iPod exists".** A screenshot that reads as a demo, a port, or a tech showcase
  has failed regardless of green gates.
- **Fidelity is measured, never asserted.** Every parity claim names a measurement in the
  reference tree, by path and SHA.
- **The core is the claim.** Zero platform imports and zero `#if` in `src/core`; every core
  test green on three backends that agree. A core gate on one backend has not tested the thesis.
- **Zero runtime JS dependencies ship** unless a spec delta justifies each one by name. The
  reference ships `three`, `gifenc`, `mp4-muxer`, `lit`, `effect` and fifty more — what happens
  to each of those is the experiment.

## Where the build stands

<!-- state:begin -->
| | |
|---|---|
| Wave | 1 of 5 — Install the factory |
| Parity | 0 GREEN / 54 |
| Substrate | 4 rows · 4 with reproduction |
| Core tests | 302 assertions / 95 tests green on `interp`, node-`js` and HL/C — `make validate` exit 0, observed 2026-08-01 |
| E2E | 8 of 9 Playwright specs pass; `test/e2e/shell.spec.ts:95` fails on the editableTime commit race — observed 2026-08-01 |
| Source | 3600 LOC of `src/*.hx` (`make loc`, 2026-08-01) |
| Blocked | no |
| State recorded | 2026-08-01 |
<!-- state:end -->

Both numbers above were observed this session, not inherited. The third backend is HL/C
(generated C compiled against `libhl`), not the HL JIT VM, which has no arm64 build —
`DOCS/SUBSTRATE.md` 2026-08-01 · FRICTION · HashLink JIT has no arm64 build.

## Roadmap

Waves are ordered by what unblocks the most rows, not by what is most fun.

**Wave 1 — the factory.** `CLAUDE.md`, `DOCS/FACTORY.md`, the eight records, `verify.sh`,
`status.sh`, `tasks/state.json`. Ends when `./status.sh` prints a board derived from disk and
`./verify.sh` exits 0. Change: `add-factory-workflow`.

**Wave 2 — the ledgers made real.** The parity row set derived mechanically from the
reference's `openspec/specs/`, the probe protocol defined, and the first three rows moved off
`UNPROBED` — including at least one that goes `RED` first. Changes: `add-parity-ledger`,
`add-substrate-feedback`.

**Wave 3 — finish what exists.** Close `add-ipod-core-and-web-shell` (one Playwright spec
open), then probe every core-and-shell parity row: `state-model`, `snapshot-state`,
`interaction-models`, `hardware-presets`, `historical-fidelity`, `now-playing-ui`.

**Wave 4 — the deep subsystems.** `add-canvas-export-pipeline`, then the design-token bridge.
These are the two rows whose verdict decides whether the thesis is interesting.

**Wave 5 — the ecosystem question.** The nine 3D rows, `pwa`, `lit-embeddable`,
`effect-boundaries`, the portfolio surfaces. This is where `SUBSTRATE.md` earns its keep.

`1.0.0` is tagged when every row in `DOCS/PARITY.md` is `GREEN`, `WEB-ONLY`, or `OUT` with a
decision behind it, **and** the user has passed the side-by-side `REVIEW` sitting. Not before.

## Open gates

Filed by sitting — the one occasion that closes each. Mirrored in `tasks/state.json.parked`.

| Sitting | Item |
|---|---|
| `DECIDE` | Approve the three Wave 1–2 changes, or veto the shape of the factory before it is built |
| `DECIDE` | D3 — is the 3D studio in scope for `1.0.0`, or `OUT` with a recorded reason? |
| `REVIEW` | Side-by-side check of the existing web shell against the reference (nothing has been visually compared yet) |

## Falsifiers

Stated up front so the experiment can fail honestly rather than be quietly redefined.

- **If more than a third of the 54 rows end `OUT`,** the answer to "can Haxe do this" is no at
  this fidelity, and that is a publishable result — not a reason to shrink the row set.
- **If the core cannot stay `#if`-free** while the web shell reaches parity, the
  compile-everywhere claim is marketing and the port is just a rewrite in a different language.
- **If `SUBSTRATE.md` ends full of FRICTION rows and empty of HOLE rows,** Haxe's ecosystem was
  never the constraint and Valoric's pitch needs a different wound.
- **If `SUBSTRATE.md` ends with no BROWNFIELD rows,** either this workflow genuinely handles
  existing code, or nobody was watching for the rows — and the second is far more likely, so
  an empty BROWNFIELD column is read as a measurement failure until proven otherwise.

## What must never happen

- The reference is modified. It is read-only ground truth; a change to it invalidates every
  measurement taken before it.
- A parity row is narrowed so the port passes it.
- A capability is called done because it looks right in a screenshot the user never saw.
- A substrate finding is deferred to "the write-up at the end". The reproduction is only cheap
  while the terminal still holds it.
