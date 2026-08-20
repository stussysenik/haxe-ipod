# Change: Add the Factory Workflow (records, gates, derived board)

## Why

This repo has 3.6k LOC of Haxe, two change proposals, and three commits — and no mechanism that
makes any of it resumable. The `README.md` reports "302 assertions green" and "8 of 9 Playwright
specs" dated 2026-07-18, numbers no session since has watched print, which is exactly the class
of defect `CLAUDE.md` calls a tick that is a claim. There is no place to record a verdict, no
board derived from disk, and no gate script that exits non-zero.

`/Users/s3nik/Desktop/valoric` already runs a proven answer to this: six interlocking records,
four roles never mixed, one `session.log` line per commit so narrative and diff map onto each
other in both directions, and gates that print what they did *not* prove. It is running in a
Haxe repo with 52 commits and 94 gates under it (`READINGS.md`, 2026-08-01).

This change installs that pattern here, adds the two records this repo needs that valoric does
not (`DOCS/PARITY.md`, `DOCS/SUBSTRATE.md` — specified in the sibling changes), and builds the
three artifacts that make the records enforceable rather than decorative: a derived board, a
cumulative gate script, and a record-integrity gate that fails when the board disagrees with
the ledgers.

**This change is also the first brownfield test of the pattern.** Valoric's factory was written
into a repo it grew up with. Running it against an existing tree with an existing reference is
where a greenfield assumption would show, and every one that shows is a `SUBSTRATE.md`
`BROWNFIELD` row — which is half of why this change is first rather than convenient.

## What Changes

- Add `tasks/Board.hx` — a Haxe tool that reads `tasks/state.json`, `DOCS/PARITY.md` and
  `DOCS/SUBSTRATE.md` and prints the board: wave, next unit, both scores, open sittings, and
  `MISFILED` when a user-owned item is sitting in `next`. Haxe computes, per the layout law, so
  the tool is typechecked by the same compiler as the product.
- Add `status.sh` — one line, execs `Board.hx`. The board is derived, never stored; a list
  written twice is a list that drifts.
- Add `verify.sh` — the cumulative gate suite: repository shape, record integrity, then the
  `Makefile` gates (`build`, `test` on three backends, `lint`). Every gate prints what it did
  not prove; a missing gate script fails rather than being skipped by absence.
- Add `tasks/Records.hx --check` — the record-integrity gate: the derived score lines in
  `PARITY.md`, `SUBSTRATE.md` and `THESIS.md` must equal what the tables actually contain, and
  `state.json` must agree with both. A hand-edited score is reporting fiction as state.
- Add `.claude/settings.json` — allowlist the read-only and gate commands so a session is not
  interrupted for `./status.sh`, and put `chrome-devtools` behind `ask` so browser driving stays
  the user's instrument.
- Replace the two inherited gate strings in `state.json` with what `make validate` actually
  prints, in the first task.

## Non-goals

- **The unattended night runner.** No `tasks/night.sh`, no branch-per-day lifecycle. There is
  one active human session and no backlog deep enough to run headless; a runner before there is
  a queue to run is the refusal `CLAUDE.md` names (D6).
- **The multi-agent tandem protocol.** Same reason: no second seat exists.
- **A Ruby scripting surface.** `sh` orchestrates and Haxe computes; a third language needs a
  caller first.
- **Any change to `src/`.** This change writes no product code. If it does, it has widened.
- **Migrating the two existing change proposals.** `add-ipod-core-and-web-shell` and
  `add-canvas-export-pipeline` keep their current shape; retrofitting them to the new task
  format is Wave 3 work and would bury this change's diff.

## Impact

- Affected specs (all new): `factory-records`, `factory-gates`, `factory-queue`
- New files: `tasks/Board.hx`, `tasks/Records.hx`, `status.sh`, `verify.sh`,
  `.claude/settings.json`
- Modified: `tasks/state.json` (gate strings replaced with observed results), `Makefile`
  (a `board` target)
- Parity rows moved: **none, deliberately.** This change buys the ability to score rows
  honestly; it scores none itself. Stated here because `openspec/config.yaml` requires a change
  that moves no parity row to say why it exists anyway.
- Depends on: D6 (factory pattern adopted), D8 (two inherited numbers unverified). Neither is
  `agreed` yet — implementation waits on the `DECIDE` sitting.
