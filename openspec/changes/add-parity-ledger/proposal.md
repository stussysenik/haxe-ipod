# Change: Add the Parity Ledger and the Probe Protocol

## Why

"Same quality as the reference" is currently a sentence. This change turns it into a number
that can go down.

The reference maintains its own capability enumeration — 54 directories under
`/Users/s3nik/Desktop/v0-ipod/openspec/specs/`, earned across 247 commits and 30 archived
changes (`DOCS/READINGS.md`, 2026-08-01). That list is the only honest row set available:
re-enumerating the surface by hand would produce a list biased toward what is easy in Haxe,
which is the one bias that would ruin the evaluation (D2).

`DOCS/PARITY.md` currently holds those 54 rows, all `UNPROBED`, and a hand-written score line.
This change makes the row set **derived** rather than transcribed, defines what a probe is, and
moves the first rows off `UNPROBED` — including at least one that lands on `RED`, because on a
54-row surface the honest early score is "measured and failing", and a ledger that only records
success gives the next session no map of where the work is (D5).

## What Changes

- Add `tasks/Parity.hx` — reads `/Users/s3nik/Desktop/v0-ipod/openspec/specs/` and asserts the
  `DOCS/PARITY.md` row set is exactly that directory listing. A row the reference does not have
  is scope creep; a missing row is the score flattering itself. Read-only against the reference.
- Add `test/probe/` — the probe suite. One probe per parity row that has one, each a `utest`
  case for core rows or a Playwright spec for shell rows, each naming its reference measurement
  by path (and by SHA where the behavior is historical) in a header comment.
- Add `make probe` — runs every probe, prints one line per row (`GREEN`/`RED` plus the number),
  and writes nothing. `tasks/Parity.hx --record` is the separate step that updates the ledger,
  so a probe run can never grade itself into the record.
- Write the first three probes: `state-model`, `hardware-presets`, `historical-fidelity`. These
  are the calibration set — the existing Haxe tree already has a reducer and presets, and the
  reference has unit tests for the latter two whose fixtures port almost directly.
- Extend `verify.sh` with the parity section (after the sibling change's record integrity).

## Non-goals

- **Probing all 54 rows.** Three rows, done properly, define the protocol. A sweep before the
  protocol is settled produces 54 probes that all have to be rewritten.
- **Making any row `GREEN` by adjusting the probe.** A probe narrowed to fit the port is
  self-grading, and it is the specific way this whole exercise could produce a flattering
  number instead of a result.
- **Deciding `OUT` for anything.** No row is written off in this change. `OUT` requires a
  `DOCS/DECISIONS.md` entry and a `DECIDE` sitting; the 3D block in particular waits on D3.
- **Reading all 54 reference `spec.md` bodies.** That is a `SCHOLAR` sitting already filed in
  `tasks/state.json.parked`. This change reads only the three it probes, and removes the
  `READINGS.md` caveat for exactly those three.

## Impact

- Affected specs (all new): `parity-ledger`, `parity-probes`
- New files: `tasks/Parity.hx`, `test/probe/` (three probes), `Makefile` target `probe`
- Modified: `DOCS/PARITY.md` (three rows leave `UNPROBED`), `DOCS/READINGS.md` (caveat removed
  for three rows, entries added for the three reference specs actually read), `verify.sh`
- Parity rows moved: `state-model`, `hardware-presets`, `historical-fidelity` — each to `RED`
  or `GREEN`, whichever the probe prints. **Predicting which is not permitted**; the change is
  complete either way and a `RED` result is not a failure of the change.
- Depends on: D1 (reference is the specification), D2 (rows are derived), D5 (`RED` is
  first-class). Requires `add-factory-workflow` tasks 2.1 and 3.1 to have landed.
