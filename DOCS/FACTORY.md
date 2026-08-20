# The Factory

How `haxe-ipod` is built. Read this to operate the system, audit it, or pick it up cold.

`CLAUDE.md` is the law — what must be true. This file is the mechanism — how the law is
executed and how to verify it was. Where the two disagree, `CLAUDE.md` wins and this file is
the bug.

## The one-paragraph version

This repo is built by a loop of four roles working from disk, not from memory. A **scholar**
reads the reference implementation and its history and writes evidence. A **teacher** turns
evidence into one spec. A **student** implements exactly one approved spec. The **user** holds
every creative and one-way-door decision and is the only one who promotes a decision to
`agreed`. Each pass writes its result to disk before it ends, so the next pass — human or
agent, hours or weeks later — resumes from files alone. Nothing important lives in a
conversation. What makes this factory different from a plain port is that every pass produces
two outputs: a step toward fidelity, and a recorded finding about what the substrate lacked.

## The records

Eight files carry the whole story. Six are the standard factory set; two carry the two loss
functions this repo exists to compute.

| Record | Answers | Written by |
|---|---|---|
| `DOCS/THESIS.md` | What are we building, why, and what is the bar | teacher, from user direction |
| `DOCS/DECISIONS.md` | Who decided what, when, at what confidence | any role; **only the user** promotes to `agreed` |
| `DOCS/READINGS.md` | What evidence a claim rests on | scholar |
| **`DOCS/PARITY.md`** | **How close to the reference we are, proven** | student, on a green probe |
| **`DOCS/SUBSTRATE.md`** | **What this port teaches Valoric** | any role, the session it hurt |
| `openspec/changes/*/` | What exactly gets built | teacher |
| `tasks/state.json` | Where the build stands right now | every pass |
| `tasks/session.log` | What happened, in order | every pass |

Plus git: one commit per completed unit, and the diff is the proof.

### The trace

Any line of code answers "why do you exist?" by walking backwards:

```
line of code
  → the task in openspec/changes/<change>/tasks.md that required it
  → the requirement in that change's specs/
  → the proposal that framed it
  → the DECISIONS.md entry the proposal cites
  → the READINGS.md entry that decision rests on
  → the measurement in /Users/s3nik/Desktop/v0-ipod, by path and SHA
```

The last hop is what this repo adds. A parity claim that bottoms out in an opinion instead of
a file in the reference tree is a broken trace, and a broken trace is a defect.

And forwards, from any commit:

```
git show <sha> -- tasks/session.log        → the one-line narrative of that commit
git log -S"<phrase>" -- tasks/session.log  → the commit that phrase describes
```

Every commit contains exactly one new `session.log` line. That is what makes the mapping
bidirectional and total: narrative → diff and diff → narrative, with no index to maintain.

**A claim with no reachable source is a defect**, not a style problem. A `READINGS.md` entry
carries an explicit caveat line when the source was not actually consumed. An honest gap is a
record; a confident gap is a lie.

## The roles

Never mixed in one session. Mixing them is how specs acquire implementation bias and
implementations acquire scope.

**Scholar** — reads the reference implementation, its git history, and the literature behind a
decision. Writes `READINGS.md` entries: source (path + SHA + line), mechanism-level takeaway,
spec-impact line. No opinions without a source. No spec text.

The scholar's distinctive beat here is **archaeology**. The reference earned its quality across
247 commits; the sequence is the signal. What broke, what was reverted, which commit taught the
lesson — `git log -S`, `git log --follow`, and the archived OpenSpec changes in
`v0-ipod/openspec/changes/archive/` are the primary sources. A capability read only off the
final tree is read at half resolution.

**Teacher** — brainstorm → converge → write ONE change under `openspec/changes/`: proposal,
spec deltas, tasks. Zero implementation code. Every non-obvious claim cites a `READINGS.md`
entry. Every task carries a **Gate:** line naming the command that proves it.

**Student** — implements exactly one approved change. If the spec is ambiguous, stop and flag
it. Never improvise around a spec — ambiguity is a bug in the spec, fixed there.

**User** — holds product shape, the visual bar, and every one-way door. Promotes decisions to
`agreed`. Runs the live visual review. Merges and commits.

## The loop

One session does exactly one unit of work, then ends. A unit is one of: one spec drafted, one
task in a `tasks.md` implemented, one probe written and run, one gate repaired, one research
pass distilled. Never two.

1. Read `tasks/state.json`, `CLAUDE.md`, and nothing else yet.
2. Pick the single next unit from `state.json.next`, honouring the `blocked` flag.
3. Do the work.
4. Verify it — the unit's own gate, not the whole suite.
5. Record, in order: `tasks.md` boxes ticked, `PARITY.md` row updated if a probe went green,
   `SUBSTRATE.md` row appended if anything hurt, `state.json` updated, one line appended to
   `tasks/session.log`.
6. End. Do not start the next unit.

The session must be resumable from disk alone. A successor that never saw this conversation
reads `state.json` and continues — if that is not true after step 5, step 5 is incomplete.

### Reading the result

```sh
./status.sh                    # the board: wave, next unit, parity score, open sittings
./verify.sh                    # the cumulative gate suite
make validate                  # build all targets + tests + lint
git log --oneline
```

## Gates

A gate is a script that exits non-zero, not a sentence that says "done". `verify.sh` runs the
cumulative suite; each subsystem carries its own beside the code it proves. Results are
recorded in `state.json.gates` with the number that proved them.

Three rules that keep gates honest:

- **A gate that only passes because a sentence exists is a defective gate.** Fix the gate
  before the surface.
- **Gates print what they did *not* prove.** A green gate with an unproven claim recorded
  beside it is worth more than a green gate that implies more than it tested.
- **Three targets or it is one third of a result.** A core gate runs on `interp`, node-`js`,
  and HashLink, and the three must agree. That agreement *is* the compile-everywhere claim; a
  core gate that runs on one backend has not tested the thesis.

**No visual gate is ever self-certified.** The face is judged by the user looking at it. An
agent may build the surface, serve it, and stop — never assert that it looks right.

### Probes — the parity instrument

A **probe** is the smallest program that settles one `PARITY.md` row. It is not an extra
artifact beside the gate; it *is* the gate for that row.

- It names the reference measurement it is checking, by path and SHA, in a comment.
- It exits non-zero when the port drifts from the reference.
- It prints its own gap: what the row still does not cover.
- Its result is written to `PARITY.md` the same session, with the date and the number.

A row moves `UNPROBED → RED → GREEN`. `RED` is a first-class, valuable state: it means the gap
is now measured instead of suspected, and it is the only honest way to score a large surface
early. A row that jumps straight to `GREEN` without a probe that was once red is a claim.

### The queue and the sittings

`state.json` carries two lists and they are not the same kind of thing.

- **`next`** is the work queue: only units an agent can actually close. A session reads it,
  takes one, and ends. It is never a place to leave a question.
- **`parked`** is what is open to the user, filed by **sitting** — the one occasion that can
  close it. `REVIEW` (eyes on a served surface), `DECIDE` (a `DECISIONS.md` promotion),
  `SCHOLAR` (sources a human must consume), `DEVICE` (something only the user's machine runs).
  `status.sh` groups by sitting so the user sits down once and clears a column rather than
  context-switching per change.

The registry is closed; a fifth sitting is added by decision, like a script name. `status.sh`
prints `MISFILED` when a user-owned item turns up in `next` — the defect is named on the board
rather than left to be read as work.

A verdict is written down once, with its date, and re-read by the next session. Re-deriving a
settled verdict is how a queue turns into a stream of questions.

## The second product — how a session feeds Valoric

`DOCS/SUBSTRATE.md` is not a retrospective written at the end. It is written *during* the unit
that hurt, because the reproduction is only cheap while the terminal still holds it.

A row is one of three kinds, and the kind decides who it is for:

| Kind | Means | Valoric reads it as |
|---|---|---|
| **Hole** | No Haxe equivalent exists; it had to be written | a capability the substrate must generate or vendor |
| **Friction** | An equivalent exists but the path was long | a docs/tooling/registry gap in the substrate |
| **Brownfield gap** | The workflow resisted working inside existing code | the greenfield assumption to delete |

Every row carries: date, kind, the capability it blocked, the reproduction (command, error,
version), the minutes lost, and the workaround taken. **The minutes are what makes the ledger
arithmetic instead of anecdote** — Valoric's claim is that it lowers this number, and a claim
about a number needs the number.

**Brownfield gaps are the highest-value rows and the easiest to miss**, because the workflow
resisting existing code feels like the code's fault. The trigger to watch for: any moment a
spec could not be written without first proposing a rewrite, or a change could not be scoped
because the record format assumed a blank tree.

## Standing bars

- **Held beside the reference, the difference must be invisible.** Not "a Haxe iPod exists".
  A screenshot that reads as a demo has failed regardless of green gates.
- **Fidelity is measured, never asserted.** Every parity claim names a measurement from
  `/Users/s3nik/Desktop/v0-ipod`.
- **Surgical minimalism.** Every line justified or absent. No placeholders, no "temporary"
  code, no steps beyond what the outcome strictly requires.
- **The core is the claim.** Zero platform imports and zero `#if` in `src/core`, three
  backends agreeing, or the thesis is untested.

## Failure modes this system is built against

| Failure | The mechanism that prevents it |
|---|---|
| Work lost when a session ends or compacts | Every unit is resumable from disk alone |
| A decision quietly reversed | `DECISIONS.md` status + binding veto, user-only promotion |
| A confident claim with no source | `READINGS.md` citation requirement + explicit caveat lines |
| "It feels the same" standing in for parity | Every row needs a probe and a reference measurement |
| A parity score that flatters itself | `UNPROBED` is the default; a row must have been red once |
| A spec only its author can implement | Specs must be self-contained; ambiguity is a spec bug |
| A green board that doesn't match reality | `status.sh` derives from `state.json`; gates print their gaps |
| A 200-file diff nobody can review | One commit per unit, one `session.log` line per commit |
| An agent asserting the face looks right | No visual gate is self-certifiable |
| A queue that grows into a stream of questions | `next` holds only agent-workable units; `MISFILED` names the leak |
| The same verdict re-derived every session | Verdicts written to disk with a date and re-read |
| The compile-everywhere claim quietly untested | Core gates run on three backends and must agree |
| The Valoric findings lost as "we'll write it up later" | `SUBSTRATE.md` written the session it hurt, with the repro |
| Substrate findings that are opinions | A row without a reproduction and a minute count is not a row |
