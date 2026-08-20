# haxe-ipod — Working Agreement

## Session Start (mandatory)

- **Read `DOCS/THESIS.md` first** — the single live source of truth: what this repo is for,
  the two loss functions, the bar, the roadmap, the open gates. Every direction already given
  lives there; never make the user re-say it.
- Then read `tasks/state.json` and the statuses in `DOCS/DECISIONS.md` before proposing anything.
- **`DOCS/FACTORY.md` is the operating manual** — roles, records, the loop, gate rules.
  This file is the law (what must be true); FACTORY.md is the mechanism (how it is executed
  and verified). Where they disagree, this file wins and FACTORY.md is the bug.

## Why this repo exists — two loss functions, not one

This is not a port for its own sake. It is a **matched-pair evaluation** with two objectives
that are optimized by the same units of work:

**L1 — Fidelity.** Rebuild `/Users/s3nik/Desktop/v0-ipod` in Haxe at the same maturity and
completeness: 247 commits of accumulated craft, 55 living OpenSpec capabilities, a 3D studio,
a deterministic export pipeline, a design-token bridge, a PWA. The bar is not "a Haxe iPod
exists"; it is *held beside v0-ipod, the difference is invisible to a user and defensible to
an engineer*.

**L2 — Substrate.** Every friction met on the way to L1 is a row in `DOCS/SUBSTRATE.md`, and
that ledger is the deliverable to Valoric. The question Valoric must answer is *"why can I
not build and keep working on a codebase and product of this shape?"* — and the answer is
only credible if it is a list of concrete, dated, reproduced frictions rather than an opinion
about ecosystems.

**The two are not in tension; L2 is a byproduct of doing L1 honestly.** A session that ships
fidelity but records no substrate finding has thrown away half its output. A session that
philosophizes about ecosystems without landing a fidelity unit has produced nothing.

**Both greenfield and brownfield, deliberately.** This repo is *brownfield with a reference*:
there is an existing 34k-LOC implementation whose behavior is law, and a partially built Haxe
tree that must be extended rather than restarted. Valoric's claim is that both shapes are
workable in it; this repo is the brownfield half of that test, and every place the workflow
only tolerates greenfield is itself a `SUBSTRATE.md` row.

## Parity Law — fidelity is measured, never asserted

**The reference is the specification.** `/Users/s3nik/Desktop/v0-ipod` is read-only ground
truth. A behavior is correct because it matches a measurement taken from the reference, not
because it seems right.

- **Every parity claim names its measurement.** A number, a golden file, a recorded trace, or
  a named commit in the reference's history. "Feels the same" is not a claim, it is a feeling.
- **`DOCS/PARITY.md` is the score, and its rows are derived, not invented.** The row set is
  the reference's own `openspec/specs/` capability list — 55 entries it earned across 247
  commits. A row is `UNPROBED` until a probe program has run; a probe that has not printed
  does not exist.
- **A probe is the smallest program that settles one row**, and it is the gate for that row.
  Probes live beside the code they prove, exit non-zero on failure, and print what they did
  *not* prove.
- **Never modify the reference.** Read it, measure it, cite it by path and line.
- **The reference's history is evidence, not just its tree.** How a capability was earned —
  what broke, what was reverted, which commit taught the lesson — is the training signal this
  experiment exists to capture. Archaeology goes in `DOCS/READINGS.md` with the commit SHA.

## Compile-Everywhere Law — the core is the claim

- `src/core/` has zero platform imports and zero `#if` branches. Conditional compilation lives
  only in `src/platform/` and `src/web/`. A `#if js` in core is a defect, not a shortcut.
- Every core test runs on **three backends** — `interp`, node-`js`, HashLink — and the three
  must agree. A test green on one target is one third of a result.
- `Dynamic` and `untyped` are FFI-boundary tools only. Neither appears in `src/core`.
- **A capability that cannot leave the browser is named as such in `PARITY.md`.** WebCodecs is
  honestly a web-only row; pretending otherwise is the failure mode. The interesting rows are
  the ones that *should* be portable and are not — those are `SUBSTRATE.md` material.

## Feel Law — the reference's face is the bar

Target class: the reference app itself, held side by side at the same viewport. A screenshot
that reads as "a Haxe demo of an iPod" has failed regardless of green gates.

- **The device is hardware, not a web page.** Geometry derives from millimeter engineering
  data; colors from OKLCH math; timing from measured constants. A magic pixel value with no
  derivation behind it is a defect — the reference does not have them and neither may this.
- **Displayed means ready.** A visible control acts, a visible value is true. No mock states,
  no dead chrome, no preview of a future surface.
- **Interaction quality is a number.** Scroll acceleration, menu transition timing, marquee
  cadence, wheel tick quantization, backlight decay — each is a measured constant from the
  reference, recorded in a spec, and asserted by a test. Feel that is not a constant is not
  yet ported.
- **No visual gate is self-certified.** Build the surface, serve it, hand the user the URL,
  and stop. The user's eyes are the only instrument that closes a visual row.

## Substrate Law — every friction is a row

While building, the moment anything costs more than it should, it gets written down the same
session in `DOCS/SUBSTRATE.md`, dated, with a reproduction. Three kinds, and the kind matters:

1. **Hole** — the Haxe ecosystem has no equivalent and one must be written (what would Valoric
   have had to generate?).
2. **Friction** — an equivalent exists but the path to it was long (bad docs, dead externs,
   a version pin, a build-graph surprise).
3. **Brownfield gap** — the workflow itself resisted working *inside* existing code: a spec
   that could not be written against code that already exists, a change that could not be
   scoped without a rewrite, a record that assumes a blank repo.

**A row with no reproduction is an opinion.** Name the command, the error, the version, the
minutes lost. That is what makes the ledger usable by Valoric instead of quotable.

## Spec-Driven Workflow

One subsystem = one spec. Specs are the source of truth; the codebase is a projection of them.

Three roles, never mixed in one session:

- **Scholar** — reads the reference implementation and its history, and the literature behind
  a decision, then writes `DOCS/READINGS.md` entries: source (path + SHA + line), the
  mechanism-level takeaway, and the spec-impact line. No opinions without a source, no spec
  text. Dispatched whenever a spec would otherwise rest on a guess about how the reference works.
- **Teacher** — brainstorm → converge → write ONE change under `openspec/changes/`. Zero
  implementation code. Every non-obvious claim cites a READINGS entry.
- **Student** — implements exactly one approved change. If the spec is ambiguous, stop and
  flag it. Ambiguity is a bug in the spec, fixed in the spec, never improvised around in code.

The **user** holds product shape, the visual bar, and every one-way door, and is the only one
who promotes a decision to `agreed`.

A spec must be self-contained: implementable by a model that never saw the originating
conversation.

## Specs

- Managed by **OpenSpec** (`openspec` CLI, v1.4.1): changes in `openspec/changes/`, living
  specs in `openspec/specs/`, config in `openspec/config.yaml`.
- Validate with `openspec validate <change> --strict --no-interactive` before calling a spec
  written. `SHALL`/`MUST` must appear on the *first line* under `### Requirement:` — reword to
  satisfy the parser, never weaken the requirement.
- **Standing approval: a change the roadmap in `DOCS/THESIS.md` already implies is approved on
  sight.** Open it, spec it, implement it, gate it — the user vetoes after, reading a working
  thing. Stop only for a genuine fork where proceeding either way wastes the work.

## Decision Model

- **Claude decides, user vetoes — for process only** (tooling, sequencing, stack mechanics).
  One line per decision with a one-line why.
- **Creative outcomes always gate on user review**: look, feel, product shape.
- Every non-trivial decision lives in `DOCS/DECISIONS.md` with status
  `proposed | contested | agreed`, who holds it, and a numeric confidence. **Only the user
  promotes to `agreed`.** A veto flips status to `contested` and reverts dependent artifact
  text the same turn.
- Restate the user's position in their own terms before any counter. One counter maximum,
  then defer and record both positions.

## Browser Review Is the User's Instrument

- **Claude never drives chrome-devtools MCP** — no navigate, click, snapshot or screenshot
  loop. When a page needs looking at: build it, start the server, hand over the URL, and stop.
- One headless shot inside a gate script (measure, dump, exit) is allowed; an interactive
  driving session is not.
- Playwright specs are gates and run freely. Hand-driving a browser is not a gate.

## Testing Cadence — the spec is the instrument, gates are the proof

- **The spec is where the thinking happens.** If implementation keeps discovering things, the
  spec was underwritten — fix it there, not with more test cycles.
- Run the **narrow gate** during feature work: `haxe build/core-interp.hxml` is ~0.1s and
  answers most questions. `make validate` runs once, at the finished-unit boundary.
- **Red before green on any bug.** A failing repro that exits 1, the smallest fix, the same
  repro at exit 0.
- **A gate that passes only because a sentence exists is a defective gate.** Fix the gate first.
- **Gates print what they did not prove.** A green gate with an honest gap beside it is worth
  more than a green gate that implies more than it tested.

## Naming Convention

Names are law; every name as short as possible without losing meaning.

- Types/enums `PascalCase`, constants `UPPER`, everything else `lowercase`. The case tells you
  the category before you read it.
- `final` by default. Exhaustive `switch` on enums, no `default` unless justified in a comment.
- No name invented where the reference already has one: a concept the reference calls
  `machinedGeometry` is called that here, so the two trees stay greppable against each other.
  **Cross-tree greppability is a hard rule** — it is what makes parity auditable.
- Comments state mechanism and constraint. A comment that argues gets deleted.

## Tooling & Layout

- **`sh` orchestrates**: run a thing, check its exit code, sequence gates. No data structures.
- **Haxe computes**: anything reading the project's own data — state, specs, parity rows. Same
  compiler as the product, so a tool is typechecked, not trusted.
  `haxe -cp tasks --run <Tool>` needs no build step.
- **Node/pnpm is test-time only** — Playwright and the dev server. **Zero runtime JS
  dependencies ship in the bundle** unless a spec delta justifies each one by name.
- No other languages. Reaching for one means the job was miscategorised, and that is a
  `SUBSTRATE.md` row before it is a script.

| Place | Holds |
|---|---|
| root | `Makefile`, `verify.sh`, `status.sh`, and the files that must sit beside them |
| `src/core/` | platform-agnostic product code — the compile-everywhere claim |
| `src/platform/`, `src/web/` | adapters and the web shell; the only place `#if` lives |
| `test/` | `utest` core suites and Playwright E2E |
| `tasks/` | the factory: state, contract, records, and its Haxe tools (PascalCase) |
| `bin/`, `www/app.js` | build output — generated, never authored, never a source of truth |
| `openspec/` · `DOCS/` | specs · records |
| `/Users/s3nik/Desktop/v0-ipod` | the reference. **Read-only. Never modified.** |

## Communication Format

Send the finished thought, not the road to it.

- **Lead with the answer or the decision, in one sentence.** Everything after it is support
  and must survive being cut.
- **One intention per reply.** Two intentions is two replies.
- Do not narrate what you are about to do and then do it. Do it, then state the result.
- **ELI19.** Plain peer language, concrete nouns, real paths. Explain the mechanism, never the
  jargon that names it.
- **Default ceiling is five sentences** unless the user names another size. A stated length is
  a standing default for the rest of the session, not a one-off.
- **Push back on complexity.** When something costs more than it buys, say so in one sentence,
  name the cheaper route, keep going. The three reflex refusals: a new file when a seam exists,
  a new abstraction before a second caller, a subsystem before the thing it serves is real.
- **Speak from the user's seat.** Every unit is a control, a response, and a latency. A
  description missing one of the three is plumbing, and that is the signal it has no user yet.
- **Every reply ends with exactly one fork**, recommendation named first, `stop`/`ship-it` as
  the alternative whenever that is live. Never a menu.

## Context Budget — 200k is the hard ceiling

- **Size the unit to the budget, not the budget to the unit.** One openspec task is usually
  right. A unit that needs two contexts was scoped wrong.
- **Land at a checkbox, never mid-edit.** A unit ends with its `tasks.md` boxes checked,
  `tasks/state.json` updated, and one `tasks/session.log` line — in that order, with budget
  left to do it.
- **At ~150k, stop opening new fronts.** Finish the proof in hand, write the records, name the
  next task by number. The handoff is the deliverable when the wall is near.
- Files over ~400 lines: extract with `rg`/`sed -n`, never a full read. Gate output through
  `tail -20`. Delegate fan-out reads so their dumps stay out of the main context.

## The Session Loss Function — two numbers, both derived from disk

```
L_port      =  (tokens × attempts) / parity_rows_turned_green
L_substrate =  substrate_rows_with_repro / substrate_rows_total
```

- **`parity_rows_turned_green`** counts only rows whose probe printed exit 0 this session and
  whose `PARITY.md` status was updated. A claimed pass is zero.
- **`attempts`** is round-trips to correctness. A first-attempt green is 1. This is the term
  the model actually controls, and a second attempt usually means the spec was underwritten —
  a defect in the spec, not in the try.
- **`L_substrate` is a quality ratio, not a count.** Ten opinions score worse than two
  reproduced frictions. Optimizing it by writing fewer rows is the failure mode; the honest
  move is to reproduce the row you already wrote.
- **Optimize the ratio, never a single term.** Zero tokens shipping nothing is `L = ∞`.
- **Recorded per session or it does not exist**: the `session.log` line carries
  `tokens=<n> attempts=<n> parity=<n>`.
- **No self-grading.** An executor that improves `L_port` by weakening a probe has divided by
  a number it wrote itself.

### Report a unit the way a systems paper reports a run

- **Objective, dated, with a target.** Not "improve the wheel" but "wheel tick quantization
  within 1 tick of reference over a 2000-sample trace, by 2026-08-05".
- **The delta is the deliverable.** `parity 0/55 → 3/55`, `TestWheel 302 → 341/0`,
  `interp+node+hl agree`. Before and after, or the claim did not happen.
- **The ablation is the red-first proof.** Delete the line that is supposed to matter, watch
  the gate go red naming the law, put it back.
- **Report the negative result.** A probe that could not be made to go red, a task already
  done, a capability that turned out unportable — these are the highest-value rows.

## Dogfood Rule — nothing load-bearing lives in chat

Any direction, verdict, or stated uncertainty a future session would need is written to its
register on disk the same session, dated — or it does not exist. Conversation history is
assumed lost between sessions; disk is the only memory.

- **Direction** → `DOCS/THESIS.md`; when it is a decision, `DOCS/DECISIONS.md` with status,
  holder, confidence.
- **Verdict** → written once with its date. A settled question is re-read, never re-derived.
- **Uncertainty** → an open question: a dated "IDK" naming who holds it and the single act
  that would close it.
- **Friction** → `DOCS/SUBSTRATE.md`, with its reproduction.

## Executor Contract

Rigor is a property of the records and the gates, never of the model.

- **Read order is fixed**: `tasks/state.json` → this file → the one change directory in play.
  Nothing else until the unit demands it.
- **The loss function is the gate**: a unit's result is its gate's exit code plus the records
  written. A pass not printed this session does not exist.
- **No self-grading**: never mark a visual gate passed, never promote a decision, never widen
  a unit. Anything that cannot be closed is filed to `parked` by sitting.
- **A tick is a claim; grep the identifier before believing it.** Before building on any
  `- [x]` you did not watch go green, run the one-line grep for the symbol its **Gate:** line
  names. A `0` means the box is fiction, and the correct first act is to un-tick it with the
  evidence inline. The same rule binds writing a tick: tick only what you just saw print.

## Queue Doctrine

- **`tasks/state.json.next` holds only what an agent can close.** Anything only the user can
  close is filed in `parked` by **sitting** — the one occasion that closes it. The registry is
  closed: `REVIEW` (the user's eyes on a served surface), `DECIDE` (a `DECISIONS.md`
  promotion), `SCHOLAR` (a source a human must consume), `DEVICE` (something only the user's
  machine can run). A USER item standing in `next` is `MISFILED`.
- **Decide once.** A verdict is written to disk with its date and re-read. Re-asking a settled
  question costs the user twice: once to answer, once to notice it was already answered.
- **Nothing sits at 90% forever.** A change whose remaining tasks all need the user is
  *implementation-complete*: archive it and route its proof to a sitting.
- **A derived number is a claim.** The board is derived from `state.json`; a bug there reports
  fiction as state, and that is a defect of the same class as a wrong gate.

## Git Policy

- One-line message, conventional prefix, ≤100 characters after `type: `. The diff tells the
  story.
- Commit boundaries: gate passed, unit complete, bug fixed. Not every file saved.
- **Claude never commits or stages files in an attended session** — the user reviews and
  commits. This protects the commit boundary as a user decision.
- `/Users/s3nik/Desktop/v0-ipod` is read-only. Never modify, never commit into it.
- Versioning is semver by commit type: `fix:` patch, `feat:` minor, `!` major, `docs:`/`chore:`
  no bump. First release is `1.0.0` when parity crosses the bar named in `DOCS/THESIS.md`.
