# Tasks — add-parity-ledger

One task is one session. Every task carries a **Gate:** line naming the exact command that
proves it and the symbol to grep if the box is ever in doubt.

**Requires `add-factory-workflow` tasks 2.1 and 3.1 to have landed** — this change's gate calls
`tasks/Board.hx` and `tasks/Records.hx`.

---

## 1. The row set becomes derived

- [ ] **1.1 — `tasks/Parity.hx --check`.**
      Lists `/Users/s3nik/Desktop/v0-ipod/openspec/specs/`, parses the capability names out of
      `DOCS/PARITY.md`, and asserts set equality both ways. Prints extras and missing separately.
      Opens the reference read-only; never writes to it.
      **Gate:** `haxe -cp tasks --run Parity --check` exits 0 and prints `54 rows, 0 extra, 0 missing`.
      Ablation: delete one row from `DOCS/PARITY.md`, re-run, watch it name that row, restore.

- [ ] **1.2 — Wire the parity section into `verify.sh`.**
      After record integrity, before the build. Prints
      `NOT PROVEN: row set matches; individual verdicts are not re-derived here`.
      **Gate:** `./verify.sh 2>&1 | grep -c "Parity Gate"` returns 1.

## 2. The probe protocol

- [ ] **2.1 — `test/probe/` and `make probe`.**
      A probe is a `utest` case (core rows) or a Playwright spec (shell rows). Each file's header
      names its reference path and SHA. `make probe` runs all of them, prints one line per row as
      `<row> <GREEN|RED> <number>` plus any `NOT PROVEN:` lines, and **writes nothing** — assert
      `git diff --quiet DOCS/PARITY.md` after the run.
      **Gate:** `make probe` exits 0 with zero probes present and prints `0 probes`; then
      `git diff --quiet DOCS/PARITY.md` exits 0.

- [ ] **2.2 — `tasks/Parity.hx --record <probe-output>`.**
      Reads a probe run's output and updates the matching rows' `Verdict` and `Proven` columns
      plus any `NOT PROVEN:` text. Refuses to write a verdict with no corresponding probe line.
      Prints a `CLAIM` warning when a row moves `UNPROBED → GREEN` with no prior `RED` in git
      history for that row.
      **Gate:** feed it a hand-made output line for a row with no probe, watch it exit non-zero.

## 3. The calibration set — three rows, whatever they print

- [ ] **3.1 — Probe `state-model`.**
      Read `v0-ipod/openspec/specs/state-model/spec.md` first and add the `DOCS/READINGS.md`
      entry (removing that row's inference caveat). Port the reference's reducer fixtures into
      `test/probe/`; assert the Haxe reducer produces the same state for the same intent
      sequence, on `interp`, node-`js` and HashLink, and that the three agree.
      **Gate:** `make probe 2>&1 | grep state-model` prints a verdict and a number; the row in
      `DOCS/PARITY.md` matches it and carries today's date.

- [ ] **3.2 — Probe `hardware-presets`.**
      Reference has `lib/ipod-classic-presets.ts` with `lib/ipod-classic-presets.test.ts`, so
      the fixtures port nearly directly. Assert every preset's derived geometry matches within a
      declared tolerance, with the tolerance justified in one line.
      **Gate:** as 3.1, for `hardware-presets`.

- [ ] **3.3 — Probe `historical-fidelity`.**
      Reference has `lib/ipod-revision-data.ts`. Assert the revision table matches field for field.
      **Gate:** as 3.1, for `historical-fidelity`.

- [ ] **3.4 — Make one of the three go red on purpose.**
      Perturb one ported value by one unit, run `make probe`, watch that row print `RED` with
      the expected/actual/tolerance triple, restore. A probe that has never failed is not known
      to work, and this is the ablation the write-up reports.
      **Gate:** the red output is pasted into the unit's write-up.

## 4. Close

- [ ] **4.1 — Record and validate.**
      `haxe -cp tasks --run Records --write` then `--check`; `./status.sh` shows the new score;
      `openspec validate add-parity-ledger --strict --no-interactive`. Append the `session.log`
      line with `tokens=<n> attempts=<n> parity=<n>` where `parity` is the number of rows that
      reached `GREEN` — **which may legitimately be 0**.
      **Gate:** `openspec validate add-parity-ledger --strict --no-interactive` exits 0.

- [ ] **4.2 — Write the substrate rows this change earned.**
      Every friction hit while porting three sets of fixtures out of TypeScript — a type that
      would not cross, a test framework mismatch, a value with no derivation to port — goes into
      `DOCS/SUBSTRATE.md` with its reproduction and minute count, the session it hurt.
      **Gate:** `DOCS/SUBSTRATE.md` has at least one dated entry referencing this change, or an
      explicit negative finding saying the port was frictionless and why that is credible.

## Handoff

Next after this: whichever calibration row landed `RED` becomes a unit in
`tasks/state.json.next`. If all three landed `GREEN`, the next unit is probing
`design-token-bridge` — it is out of natural order deliberately, because a large fraction of the
visual rows are blocked behind it and that blocking relationship is itself the finding
(`DOCS/PARITY.md`, Probe order).
