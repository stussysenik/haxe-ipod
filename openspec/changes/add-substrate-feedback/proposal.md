# Change: Add the Substrate Feedback Loop

## Why

The second reason this repo exists is to answer a question `/Users/s3nik/Desktop/valoric` cannot
answer from inside itself:

> **Why can I not build and keep working on a codebase and product of this shape inside Valoric?**

That question is only answerable with concrete, dated, reproduced frictions. An opinion about
ecosystems is not an answer, and it is not usable by anyone's roadmap. Valoric's claim is that
both greenfield and brownfield projects are workable inside it; this repo is the brownfield half
of that test — an existing 3.6k-LOC Haxe tree extended against an existing 34k-LOC reference,
never restarted.

`DOCS/SUBSTRATE.md` currently holds the format and four open questions and zero rows. Zero rows
is the correct starting state, but it becomes a measurement failure the moment real work happens
without producing any. The specific risk this change exists to prevent: **substrate findings
deferred to "the write-up at the end"**, by which time the terminal no longer holds the
reproduction and the row degrades into a recollection.

## What Changes

- Add `tasks/Substrate.hx` — validates every row carries all seven fields (blocked / wanted /
  reproduction / workaround / minutes / valoric implication / status), computes
  `rows_with_reproduction / rows_total`, and refuses a row whose `Reproduction` field contains no
  command and no version string.
- Add the **capture prompt** to the unit-close sequence: `tasks/Records.hx --check` fails when a
  session's `session.log` line reports `attempts>1` but the session added no substrate row and no
  explicit negative finding. More than one attempt means something resisted; the resistance is
  the data.
- Add `tasks/Substrate.hx --export` — renders the ledger as a single Markdown document keyed by
  kind and sorted by minutes descending, which is the artifact handed to Valoric. Highest-cost
  frictions first, because that is the order a roadmap reads.
- Backfill the rows this repo has already earned but never recorded: `.toolchain/` absent so
  `make bootstrap` has never run here, and the 2026-07-18 gate numbers standing unverified for
  two weeks (D8). Both are real findings about picking up an existing tree.
- Extend `verify.sh` with the substrate section.

## Non-goals

- **Grading Valoric.** This ledger describes what happened here. Whether Valoric would have
  prevented a given row is a one-sentence implication field, not an assessment, and not this
  repo's call to make.
- **A row per annoyance.** The minute count is the filter: something that cost two minutes and
  had an obvious fix is not a substrate finding, it is a Tuesday.
- **Predicting the holes.** No row is written for a friction not yet met. The four open
  questions in `DOCS/SUBSTRATE.md` are questions, and they stay questions until a probe answers
  one.
- **Automating the capture.** A tool cannot tell that something hurt. The tool checks the row's
  shape; the session writes the row.

## Impact

- Affected specs (all new): `substrate-ledger`
- New files: `tasks/Substrate.hx`
- Modified: `DOCS/SUBSTRATE.md` (two backfilled rows), `tasks/Records.hx` (the attempts>1 check),
  `verify.sh`
- Parity rows moved: **none.** This change buys the second loss function. Stated explicitly
  because `openspec/config.yaml` requires a change that moves no parity row to say why it exists.
- Depends on: D4 (two loss functions), D6 (factory adopted), D8 (inherited numbers unverified).
  Requires `add-factory-workflow` task 3.1.

## Risk

The honest one: **this ledger is easiest to optimize by writing fewer rows.** `L_substrate` is a
ratio, so an empty ledger scores undefined and a single well-reproduced row scores 1.0. The
mechanism against it is not arithmetic — it is the falsifier already recorded in
`DOCS/THESIS.md`: an empty `BROWNFIELD` column is read as a measurement failure until proven
otherwise, and the `attempts>1` check makes a silent session cost a gate failure rather than
nothing.
