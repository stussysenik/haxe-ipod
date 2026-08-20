# Tasks — add-substrate-feedback

One task is one session. Every task carries a **Gate:** line naming the exact command that
proves it and the symbol to grep if the box is ever in doubt.

**Requires `add-factory-workflow` task 3.1** — this change extends `tasks/Records.hx`.

---

## 1. The row shape is enforced

- [ ] **1.1 — `tasks/Substrate.hx --check`.**
      Parses `DOCS/SUBSTRATE.md`, asserts every row carries all seven fields and exactly one kind
      from `HOLE|FRICTION|BROWNFIELD`, and refuses a reproduction field with no command and no
      version string. Computes `rows_with_reproduction / rows_total` and the per-kind counts.
      Prints `BROWNFIELD column empty — measurement failure until proven otherwise` when there
      are none and three or more units have run (count units from `tasks/session.log`).
      **Gate:** `haxe -cp tasks --run Substrate --check` exits 0 on the current file; then add a
      row missing its minutes field, re-run, watch it name the field, remove it.

- [ ] **1.2 — Wire the substrate section into `verify.sh`, and the score into `Records.hx`.**
      The `<!-- score:begin -->` region of `DOCS/SUBSTRATE.md` becomes derived like the parity
      one. Section prints `NOT PROVEN: row shape only; whether a finding is real is not machine-checkable`.
      **Gate:** `./verify.sh 2>&1 | grep -c "Substrate Gate"` returns 1; hand-edit the score
      region and watch `Records.hx --check` fail.

## 2. The capture prompt

- [ ] **2.1 — `attempts>1` implies a finding.**
      Extend `tasks/Records.hx --check`: parse the last `tasks/session.log` line; if it reports
      `attempts=` greater than 1 and that session's commit touched no substrate row and added no
      line matching `negative finding`, exit non-zero naming the log line.
      **Gate:** write a scratch log line with `attempts=3` and no row, run `--check`, watch it
      fail naming that line, then revert the scratch line.

## 3. Backfill what this repo already earned

- [ ] **3.1 — Two rows from picking up this tree.**
      Write both properly, with reproductions:
      (a) `.toolchain/` is absent, so `make bootstrap` has never run in this environment and
      every gate number in `README.md` is inherited rather than observed — kind `BROWNFIELD`,
      because the cost is specifically the cost of arriving at an existing tree whose green
      claims cannot be re-checked without a bootstrap step nobody documented as mandatory.
      (b) The 2026-07-18 gate numbers stood unverified for two weeks and were about to be built
      on (D8) — kind `BROWNFIELD`, implication: the substrate must make "this number was
      observed at time T by run R" a property of the record, not a sentence in a README.
      Minutes for both are the honest cost of establishing ground truth this session.
      **Gate:** `haxe -cp tasks --run Substrate --check` prints `2 rows, 2 with reproduction`.

## 4. The export

- [ ] **4.1 — `tasks/Substrate.hx --export`.**
      Groups by kind, sorts by minutes descending, prints the total minutes per kind, and omits
      rows failing the reproduction check while printing how many were omitted and why.
      Writes to stdout only — the artifact is produced on demand, never stored, so it cannot
      drift from the ledger.
      **Gate:** `haxe -cp tasks --run Substrate --export | head -20` shows the highest-minute
      row first within its kind; grep `TOTAL MINUTES` returns ≥1.

## 5. Close

- [ ] **5.1 — Record and validate.**
      `haxe -cp tasks --run Records --write` then `--check`; `./status.sh` shows the substrate
      score; `openspec validate add-substrate-feedback --strict --no-interactive`. Append the
      `session.log` line.
      **Gate:** `openspec validate add-substrate-feedback --strict --no-interactive` exits 0.

- [ ] **5.2 — Hand the export to the user, do not send it.**
      Run `--export`, write the output to `DOCS/for-valoric-<date>.md`, and file a `DECIDE` item
      in `tasks/state.json.parked`: whether it goes to `/Users/s3nik/Desktop/valoric` and in what
      form. Crossing into another repo is the user's act, the same way committing is.
      **Gate:** the file exists and a `DECIDE` item naming it is in `parked`.

## Handoff

After this change both loss functions are computable from disk and `./status.sh` reports both.
Everything after it is Wave 3: close `add-ipod-core-and-web-shell`, then probe the core-and-shell
parity rows in the order `DOCS/PARITY.md` records under "Probe order".
