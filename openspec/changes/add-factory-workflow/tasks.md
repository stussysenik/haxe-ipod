# Tasks — add-factory-workflow

One task is one session. Every task carries a **Gate:** line naming the exact command that
proves it and the symbol to grep if the box is ever in doubt.

**Do not start until D6 and D8 are promoted to `agreed` by the user** (the `DECIDE` sitting).

---

## 1. Ground truth first

- [x] **1.1 — Bootstrap the toolchain and observe the real gate results.**
      Run `make bootstrap`, then `make validate`, then `pnpm install && make e2e`. Replace the
      two `INHERITED, NOT OBSERVED` strings in `tasks/state.json.gates` with exactly what
      printed — including the failures. Update the two marked rows in `DOCS/THESIS.md`.
      If `make bootstrap` does not complete, that is not a blocker for this task: record what
      broke, with versions, as the first `DOCS/SUBSTRATE.md` row (kind `FRICTION`), and record
      the gate as `BOOTSTRAP FAILED` with the error.
      **Gate:** `make validate; echo "exit=$?"` — and grep `INHERITED` in `tasks/state.json`
      returns `0`.

## 2. The derived board

- [x] **2.1 — `tasks/Board.hx`.**
      A Haxe tool, no build step (`haxe -cp tasks --run Board`). Reads `tasks/state.json`,
      `DOCS/PARITY.md` and `DOCS/SUBSTRATE.md`. Prints: wave and title, the current unit, the
      parity score as `GREEN/54` with the `RED`/`UNPROBED` split, the substrate score as
      `rows_with_repro/rows_total`, the next three units, and open sittings grouped by
      `REVIEW`/`DECIDE`/`SCHOLAR`/`DEVICE`. Prints `MISFILED` for any `next` entry whose text
      begins with a sitting prefix.
      Parse the ledgers by counting table rows, not by reading the score line — the score line
      is output, never input.
      **Gate:** `haxe -cp tasks --run Board` exits 0 and prints `0 GREEN / 54`; grep `MISFILED`
      in `tasks/Board.hx` returns ≥1.

- [x] **2.2 — `status.sh`.**
      Two lines: `cd "$(dirname "$0")"` then `exec haxe -cp tasks --run Board`. Nothing else —
      any logic here is a second rendering of the board.
      **Gate:** `./status.sh` exits 0 and its output is byte-identical to
      `haxe -cp tasks --run Board`.

- [x] **2.3 — `Makefile` target `board`.**
      One line, calls `./status.sh`, so the board is reachable the same way as every other gate.
      **Gate:** `make board` exits 0.

## 3. Record integrity

- [x] **3.1 — `tasks/Records.hx --check`.**
      Asserts, and names both numbers on every failure:
      the `<!-- score:begin -->` region of `DOCS/PARITY.md` equals its own table counts;
      the same for `DOCS/SUBSTRATE.md`; the `<!-- state:begin -->` block in `DOCS/THESIS.md`
      agrees with `tasks/state.json`; `state.json.parity.total` equals the row count;
      every `parked` entry begins with a sitting from the closed registry;
      no `next` entry begins with a sitting prefix;
      all eight records exist;
      `tasks/session.log` timestamps are non-decreasing and match
      `^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}[+-]\d{4} [A-Z]+ `.
      **Gate:** `haxe -cp tasks --run Records --check` exits 0; then hand-corrupt the
      `PARITY.md` score line, re-run, watch it exit non-zero naming both numbers, and restore.
      That ablation is the proof the check is load-bearing — record it in the write-up.

- [x] **3.2 — `tasks/Records.hx --write`.**
      Regenerates the three `<!-- ... -->` regions from the ledgers so no session hand-edits a
      derived number. Never touches anything outside the marked regions.
      **Gate:** `--write` then `--check` exits 0; `git diff --stat` shows only lines inside
      marked regions changed.

## 4. The cumulative suite

- [x] **4.1 — `verify.sh`.**
      In order: repository shape (the layout table in `CLAUDE.md` — `src/core` contains no
      `#if` and no `untyped`, `bin/` is gitignored, no stray languages), then
      `Records.hx --check`, then `make build`, `make test`, `make lint`. Each section prints a
      header and, on pass, a `NOT PROVEN:` line naming what it did not cover. A missing gate
      script prints `FAIL: <path> is missing — a gate cannot be skipped by absence` and fails.
      Ends with `ALL GATES PASSED` or `SOME GATES FAILED` and the matching exit code.
      **Gate:** `./verify.sh; echo "exit=$?"` — and `grep -c "NOT PROVEN" verify.sh` returns ≥3.

- [x] **4.2 — The `#if`-in-core check has an ablation.**
      Add a `#if js` line to a scratch file under `src/core`, run `./verify.sh`, watch it go red
      naming the compile-everywhere law, remove it. A shape check that has never gone red is
      not known to work.
      **Gate:** the red output is pasted into the unit's write-up in `tasks/session.log`.

## 5. Session ergonomics

- [x] **5.1 — `.claude/settings.json`.**
      `permissions.allow`: `./status.sh`, `./verify.sh`, `make board`, `make validate`,
      `haxe -cp tasks --run *`, `haxe --version`, `openspec validate:*`, `openspec list:*`,
      read-only git (`status`, `log`, `diff`, `show`, `ls-files`, `rev-parse`), `grep:*`,
      `rg:*`, `ls:*`, `wc:*`, `sed -n:*`.
      `permissions.ask`: the chrome-devtools MCP server — browser driving is the user's
      instrument and the prompt appearing means stop and hand over, not ask for approval.
      No `git add`/`git commit` in the allowlist: Claude never commits in an attended session.
      **Gate:** `./status.sh` runs without a permission prompt in a fresh session.

- [x] **5.2 — `SessionStart` hook runs `./status.sh`.**
      So every session opens on the board rather than on a question.
      **Gate:** a fresh session's first output includes the parity score.

## 6. Close

- [x] **6.1 — Validate the change and record the unit.**
      `openspec validate add-factory-workflow --strict --no-interactive`. Then update
      `tasks/state.json`, append the `session.log` line with
      `tokens=<n> attempts=<n> parity=0`, and write the results table: objective, the deltas,
      the two ablations from 3.1 and 4.2, and every negative result — a gate that could not be
      made to go red is the highest-value row in the table.
      **Gate:** `openspec validate add-factory-workflow --strict --no-interactive` exits 0.

- [x] **6.2 — Answer the brownfield question in writing.**
      This change is the first run of a greenfield-born workflow against an existing tree.
      Append to `DOCS/SUBSTRATE.md` every place a record format, a task shape, or a gate
      assumed a blank repo — or, if there were none, write that finding explicitly with the
      evidence, because an empty `BROWNFIELD` column is read as a measurement failure until
      proven otherwise (`DOCS/THESIS.md`, Falsifiers).
      **Gate:** `DOCS/SUBSTRATE.md` contains at least one dated entry referencing this change,
      whether a row or an explicit negative finding.

## Handoff

Next change after this one: `add-parity-ledger`. It needs `tasks/Board.hx` (task 2.1) and
`tasks/Records.hx` (task 3.1) to exist, because its own gate asserts that the 54-row table
matches `/Users/s3nik/Desktop/v0-ipod/openspec/specs/` and that the derived score agrees.
