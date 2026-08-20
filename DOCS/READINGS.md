# Readings

Evidence. Every entry: the source (path, SHA, or URL), the mechanism-level takeaway, and the
spec-impact line. No opinions without a source.

**An entry whose source was not actually consumed carries an explicit caveat line.** An honest
gap is a record; a confident gap is a lie.

The scholar's distinctive beat in this repo is **archaeology**: the reference earned its
quality across 247 commits, and the sequence is the signal. A capability read only off the
final tree is read at half resolution. Primary sources, in order of value:

```sh
cd /Users/s3nik/Desktop/v0-ipod
ls openspec/specs/                       # the capability enumeration — the PARITY.md row set
ls openspec/changes/archive/             # 30 archived changes: what shipped and in what order
git log --oneline --reverse              # the growth curve, 247 commits
git log -S"<symbol>" --oneline           # the commit that introduced or removed a mechanism
git log --follow -- <path>               # how one file's design actually settled
```

---

### 2026-08-01 · The reference's own capability enumeration

- **Source:** `/Users/s3nik/Desktop/v0-ipod/openspec/specs/` — 54 directories, listed 2026-08-01.
- **Mechanism:** the reference runs OpenSpec with a living `specs/` tree and an
  `openspec/changes/archive/` of 30 completed changes. Its capability set is therefore
  explicit and maintained, not inferred from the file tree.
- **Spec impact:** this list *is* the row set of `DOCS/PARITY.md` (D2). Parity is scored
  against the reference's own account of what it does, which removes the temptation to
  enumerate a surface biased toward what is easy in Haxe.
- **Caveat:** the directory names were listed; **the individual `spec.md` bodies have not been
  read**. Each row's `Reference mechanism` column is inferred from `package.json` dependencies
  and `lib/` filenames, not from the spec text. Any row promoted past `UNPROBED` must have its
  reference spec read first, and this caveat removed for that row.

### 2026-08-01 · The reference's dependency surface

- **Source:** `/Users/s3nik/Desktop/v0-ipod/package.json`, dependencies block, read 2026-08-01.
- **Mechanism:** ~50 runtime dependencies. The load-bearing clusters are 3D
  (`three`, `@react-three/fiber`, `@react-three/drei`, `@react-three/postprocessing`,
  `postprocessing`, `@theatre/core`, `@theatre/r3f`, `@theatre/studio`), export
  (`gifenc`, `mp4-muxer`, `html-to-image`, `html2canvas`), state (`xstate`, `@xstate/react`,
  `effect`), styling (`@vanilla-extract/css`, `unocss`), embedding (`lit`), content
  (`pocketbase`), and platform (`@ducanh2912/next-pwa`, `cmdk`, `vaul`,
  `react-resizable-panels`).
- **Spec impact:** each cluster maps to a block of `PARITY.md` rows and is the unit at which a
  `SUBSTRATE.md` `HOLE` will be found or not. The 3D cluster is the largest single bet (nine
  rows) and is why D3 exists.
- **Caveat:** dependency presence is not usage depth. `lodash` and `date-fns` may be incidental;
  `three` obviously is not. Depth per cluster is unmeasured.

### 2026-08-01 · The factory pattern, as run in `valoric`

- **Source:** `/Users/s3nik/Desktop/valoric/DOCS/FACTORY.md` (189 lines),
  `/Users/s3nik/Desktop/valoric/CLAUDE.md` (674 lines),
  `/Users/s3nik/Desktop/valoric/tasks/loop.md`, `verify.sh`, `status.sh`,
  `openspec/config.yaml` — all read in full 2026-08-01.
- **Mechanism:** six interlocking records; four roles never mixed in one session; a
  bidirectional trace (one `session.log` line per commit, so narrative → diff and diff →
  narrative with no index to maintain); gates as scripts that exit non-zero and print what they
  did *not* prove; a two-list queue where `next` holds only agent-closable units and `parked`
  is filed by *sitting* rather than by change; a derived board (`status.sh` execs
  `haxe -cp tasks --run Readme board`) so no list is written twice.
- **Spec impact:** adopted here wholesale (D6), plus two records — `PARITY.md` and
  `SUBSTRATE.md` — because this repo measures itself against an external reference and reports
  back. Deliberately not adopted: `tasks/night.sh`, the tandem protocol, and the Ruby surface,
  none of which has a caller here yet.
- **Observed detail worth keeping:** valoric's `state.json.gates` records `ledger_fold` as
  *passing, with `structural sharing NOT PROVEN`* recorded beside it. That shape — a green gate
  carrying its own honest gap — is the single most transferable habit in the pattern and is why
  `PARITY.md` rows have a `RED` state at all.

### 2026-08-01 · This repo's inherited ground truth

- **Source:** `/Users/s3nik/Desktop/haxe-ipod/README.md`, `Makefile`,
  `openspec/changes/add-ipod-core-and-web-shell/tasks.md` (25 of 29 ticked), git log (3 commits).
- **Mechanism:** ~3.6k LOC across 35 `.hx` files; `make validate` = build all targets + utest
  on `interp`/node/`hl` + checkstyle + LOC report; `make e2e` runs Playwright against the built
  web bundle. Toolchain is project-local under `.toolchain/` via `make bootstrap`.
- **Spec impact:** Wave 3 closes this change rather than restarting it — the brownfield
  constraint is deliberate and is half of what this repo is testing.
- **Caveat (load-bearing):** the README's "302 assertions green" and "8 of 9 Playwright specs"
  are dated 2026-07-18 and were **not re-run** on 2026-08-01. `.toolchain/` does not exist in
  the working tree, so `make bootstrap` has not been run in this environment either. Both
  numbers are inherited claims (D8) and the first unit to run `make validate` replaces them.

---

## Not yet read — named so the gap is visible

Each of these is a real hole in the evidence base. They are listed rather than silently
skipped, and the sitting that closes each is `SCHOLAR`.

- **The 54 `spec.md` bodies** in `v0-ipod/openspec/specs/`. Until read, every
  `Reference mechanism` cell in `PARITY.md` is an inference.
- **The 30 archived changes** in `v0-ipod/openspec/changes/archive/`. This is the growth
  sequence — what shipped, in what order, and what each change said it was buying. It is the
  single richest unread source in the experiment.
- **The commit history as a curve.** 247 commits, sampled only 36 subject lines. The reverts,
  the calibration commits (`fix: nudge START+PROGRESS+END group 2px right`), and the
  fidelity-chasing runs are where the actual craft is recorded.
- **`lib/export-utils.ts`** (~2.6k LOC) and the `lib/export/` tree. `add-canvas-export-pipeline`
  makes a structural claim about replacing it that currently rests on the proposal's summary,
  not on having read it.
