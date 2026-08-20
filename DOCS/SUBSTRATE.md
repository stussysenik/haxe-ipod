# Substrate Ledger — what this port teaches Valoric

The second deliverable. Every friction met while chasing parity, recorded the session it hurt,
with a reproduction. This file is the artifact handed back to
`/Users/s3nik/Desktop/valoric` to answer one question:

> **Why can I not build and keep working on a codebase and product of this shape inside Valoric?**

That question is only answerable with a list of concrete, dated, reproduced frictions. An
opinion about ecosystems is not an answer, and it is not billable to anyone's roadmap.

## Row kinds

| Kind | Means | Valoric reads it as |
|---|---|---|
| **HOLE** | No Haxe equivalent exists; it had to be written | a capability the substrate must generate or vendor |
| **FRICTION** | An equivalent exists but the path to it was long | a docs / tooling / registry gap |
| **BROWNFIELD** | The workflow resisted working *inside* code that already exists | a greenfield assumption to delete |

**BROWNFIELD is the highest-value kind and the easiest to miss**, because a workflow resisting
existing code feels like the code's fault. Two triggers to watch for, both of which mean a row:

- A spec could not be written without first proposing a rewrite.
- A change could not be scoped because a record format assumed a blank tree.

## Row format

Every row carries all seven fields. A row missing the reproduction or the minutes is an
opinion with a table around it, and gets deleted rather than kept.

```
### <date> · <KIND> · <short title>

- **Blocked:** which PARITY.md row or task this was in service of
- **Wanted:** the capability in one sentence, in user terms
- **Reproduction:** the exact command, the exact error, the exact versions
- **Workaround:** what was actually done
- **Minutes:** wall-clock cost, honestly
- **Valoric implication:** one sentence — what the substrate would have to do
- **Status:** `open` | `closed by <valoric change>` | `wontfix (<reason>)`
```

The **minutes** field is what makes this arithmetic instead of anecdote. Valoric's whole claim
is that it lowers this number; a claim about a number needs the number.

## The second loss function

```
L_substrate = rows_with_reproduction / rows_total
```

Optimizing it by writing fewer rows is the failure mode. The honest move when the ratio drops
is to go back and reproduce a row already written, not to stop writing them.

<!-- score:begin -->
**4 rows · 4 with reproduction · 0 HOLE · 1 FRICTION · 3 BROWNFIELD — as of 2026-08-01**
<!-- score:end -->

---

## Open questions this ledger exists to settle

Dated, with the single act that closes each. These are **not** rows — they are the questions
rows will answer. Written down so no session re-derives them.

- **2026-08-01 · Can a Haxe core carry the 3D studio at all?** Nine `PARITY.md` rows sit on
  `three` + `@react-three/fiber` + `@theatre/core`. Closed by: probing `3d-product-fidelity`
  and recording whether the path is externs over `three`, a WebGL renderer written here, or
  `OUT`. Held by: the student who takes that row.
- **2026-08-01 · Does the design-token bridge survive leaving TypeScript?** Closed by: probing
  `design-token-bridge` — can `v0-ipod/design-tokens/` become typed Haxe data with no hand
  transcription? Held by: the student who takes that row.
- **2026-08-01 · Is the export pipeline genuinely smaller in Haxe, or does it only look
  smaller on paper?** `add-canvas-export-pipeline` argues rendering a ViewModel replaces DOM
  cloning and rasterization. Closed by: a LOC + output-equality probe against the reference's
  `lib/export-utils.ts`. Held by: the student who takes that row.
- **2026-08-01 · Where does this workflow assume a blank repo?** The factory pattern was
  written for a greenfield tree and is being run here against an existing 3.6k-LOC Haxe port
  *and* a 34k-LOC reference. Closed by: the first three units run under it, each asked
  explicitly whether any record fought the existing code. Held by: every session.

## Rows

<!-- rows:begin -->
### 2026-08-01 · FRICTION · HashLink JIT has no arm64 build, so target 3 of 3 cannot run

- **Blocked:** `add-factory-workflow` 1.1 — observing `make validate`, which is the gate behind
  every future parity probe. The Compile-Everywhere Law requires `interp` + node-`js` + HashLink
  to agree; without a HashLink runtime the law is unenforceable on this machine.
- **Wanted:** run the same core test suite on the HashLink VM, on the machine the work happens on.
- **Reproduction:**
  ```
  $ brew install hashlink          # hashlink 1.15, macOS 15 (Darwin 25.3.0), arm64
  ==> hashlink
  The HashLink/JIT virtual machine (hl) is not installed as only
  HashLink/C native compilation is supported on ARM processors.
  See https://github.com/HaxeFoundation/hashlink/issues/557

  $ hl bin/core.hl
  zsh: command not found: hl
  ```
  Upstream issue open since 2021. Homebrew ships the C runtime (`libhl.dylib`, `hl.h`) but no VM.
- **Workaround:** target 3 of 3 now runs as **HL/C** — `haxe build/core-common.hxml -hl bin/hlc/core.c`,
  then `cc -O1 -o bin/core-hlc bin/hlc/*.c -I bin/hlc -I $(brew --prefix hashlink)/include
  -L $(brew --prefix hashlink)/lib -lhl`, then `./bin/core-hlc`. 302 assertions, exit 0, agreeing
  with `interp` and node. `Makefile:test-hl` picks the VM when `hl` is on PATH and falls back to
  HL/C otherwise. Two extra steps also required: `haxelib install hashlink` (the `-hl` C target
  errors `Library hashlink is not installed` without it, which the error text does not connect
  to a haxelib), and knowing that "automatic native compilation not yet implemented" is a
  *success* message, not a failure.
- **Minutes:** 22
- **Valoric implication:** a "compile everywhere" promise is only as wide as the runtimes that
  actually ship for the developer's host arch. The substrate must either provide the missing
  runtime (build HL/C transparently) or report the target as unavailable up front, rather than
  letting a build file name a backend that cannot execute.
- **Status:** `open` — HL/C covers the assertion gate, but no HashLink VM parity has been observed.

### 2026-08-01 · BROWNFIELD · The pinned toolchain bootstrap is linux64-only, and its exports break the host toolchain

- **Blocked:** `add-factory-workflow` 1.1 — `make validate` could not run at all before this was fixed.
- **Wanted:** run the project's own gate on the machine the project is being written on.
- **Reproduction:**
  ```
  $ make bootstrap
  >> Installing Haxe 4.3.7
  curl: (56) Recv failure: Connection reset by peer
  make: *** [bootstrap] Error 56

  $ grep -n 'linux64\|uname\|darwin' scripts/bootstrap.sh
  26:  ".../haxe-4.3.7-linux64.tar.gz"
  39:  ".../neko-2.4.1-linux64.tar.gz"
  43:  mv "$TC"/neko-*-linux64 "$TC/neko"
  ```
  The network error is transient (the same URL returns 200 on retry); the platform hardcoding is
  not — there is no `uname` branch, so on macOS `.toolchain/` can only ever hold ELF binaries.
  Worse, `mkdir -p "$TC"` runs *before* the first download, so a failed bootstrap still leaves
  `.toolchain/` present. `Makefile:1-14` exported `NEKOPATH`/`HAXE_STD_PATH`/`PATH` into that
  empty directory unconditionally, so every gate then died on the host toolchain:
  ```
  $ make validate
  haxe build/core-node.hxml
  Error: Uncaught exception - load.c(237) : Failed to load library : std.ndll
  make: *** [build-core] Error 1
  ```
  while the identical command with a clean environment (`haxe build/core-interp.hxml`) exited 0.
- **Workaround:** guarded the export block on `$(HAXE_ROOT)/haxe` existing — the binary, not the
  directory, because the directory is exactly what a failed bootstrap leaves behind. `make validate`
  now exits 0 against the Homebrew toolchain, which happens to be the pinned 4.3.7.
- **Minutes:** 18
- **Valoric implication:** the brownfield failure is that a repo can carry an environment contract
  it has never satisfied on the host reading it — README, Makefile and `state.json` all described
  a toolchain that had never been installed here, and the records read green. A substrate working
  inside existing code must verify the environment contract before trusting any inherited claim,
  and must treat a partially-created install directory as absent rather than present.
- **Status:** `open` — the Makefile is repaired; `scripts/bootstrap.sh` is still linux64-only.

### 2026-08-01 · BROWNFIELD · The record-integrity gate could not pass on a tree whose state block was hand-authored

- **Blocked:** `add-factory-workflow` 3.1/3.2 — `Records.hx --check` is supposed to exit 0 as
  its own gate, before `--write` exists.
- **Wanted:** prove the records agree with each other on a tree that was never machine-maintained.
- **Reproduction:**
  ```
  $ haxe -cp tasks --run Records --check   # first run, before --write ever ran
  FAIL: DOCS/SUBSTRATE.md score line is unparsable — expected **2 rows · 2 with reproduction ...**
  FAIL: state block Wave row is "**1 of 5** — installing the factory" but state.json says "1 of 5 — Install the factory"
  FAIL: state block Parity row is "**0 GREEN / 54** — no probe has run" but DOCS/PARITY.md counts 0 GREEN / 54
  FAIL: state block Substrate row is "**0 rows**" but DOCS/SUBSTRATE.md counts 2 rows · 2 with reproduction
  ```
  The THESIS state block had been authored by hand with bold markers, prose suffixes, and a
  stale substrate count; the ledger score line had drifted from its own table.
- **Workaround:** the gate is really `--write` then `--check` — the tool regenerates the three
  marked regions from the ledgers, and the check then passes on the machine-maintained tree.
  First `--write` also fixed the drift (Substrate 0 → 2 rows). Written gates that assume a
  blank or canonical tree fail once, on the first run against a real tree — the honest order
  is write-then-check, not check-then-write.
- **Minutes:** 10
- **Valoric implication:** an integrity gate must not assume its own maintenance; the first
  run of any check tool against an existing tree will find drift, and the fix is a
  write-mode that heals it, not a check that is hand-patched to pass.
- **Status:** `open` — the two-run order is recorded in the change's tasks.md gate, not yet in
  the spec itself.

### 2026-08-01 · BROWNFIELD · `Records --write` is idempotent only by construction, and there is no gate proving it

- **Blocked:** `add-factory-workflow` 3.2 — "git diff --stat shows only lines inside marked
  regions changed" is a human-readable gate, not a machine one.
- **Wanted:** a machine check that `--write` never touches anything outside the marked regions.
- **Reproduction:** the only evidence is manual:
  ```
  $ haxe -cp tasks --run Records --write && haxe -cp tasks --run Records --write
  $ git diff DOCS/THESIS.md   # empty after the second run — idempotent by eyeball
  ```
  A `--write` bug that rewrote a file outside the region (or corrupted the region itself)
  would survive both runs and pass this gate, because no assertion runs between them.
- **Workaround:** none yet — the idempotence was demonstrated once by diffing the three
  record files before/after a second `--write` (all empty), and the demonstration was not
  turned into a script.
- **Minutes:** 15
- **Valoric implication:** a writer tool is only as trusted as its region-boundary test; the
  substrate should treat "writer never escapes its region" as a property with an ablation,
  not a promise.
- **Status:** `open` — could become a probe: write, write, diff == empty, exit non-zero otherwise.
<!-- rows:end -->
