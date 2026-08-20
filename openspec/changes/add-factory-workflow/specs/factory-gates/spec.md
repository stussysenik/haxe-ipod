# factory-gates

## ADDED Requirements

### Requirement: A gate SHALL be a script that exits non-zero

A gate SHALL be an executable that returns a non-zero exit code on failure. A sentence asserting
that something works is not a gate, and a gate that passes only because a sentence exists is
itself the defect.

#### Scenario: A prose-only claim does not pass

- **WHEN** a gate's assertion can be satisfied by editing a Markdown file without changing behavior
- **THEN** the gate is defective and is fixed before the surface it claims to prove

#### Scenario: A missing gate script fails rather than skips

- **WHEN** `./verify.sh` reaches a gate whose script file is absent
- **THEN** it prints `FAIL: <path> is missing — a gate cannot be skipped by absence`
- **AND** the cumulative run exits non-zero

### Requirement: Every gate SHALL print what it did not prove

A gate's output SHALL name the claims adjacent to it that it does not cover, so a green result
cannot be read as implying more than it tested.

#### Scenario: A green gate carries its gap

- **WHEN** a gate passes but a related property is untested
- **THEN** the gate prints that property with a `NOT PROVEN` marker
- **AND** the same text is recorded in `tasks/state.json.gates` beside the pass

### Requirement: Core gates SHALL run on three backends that agree

A gate over `src/core` SHALL execute the same suite on `interp`, node-`js` and HashLink, and
SHALL fail when the three do not produce identical results. A core gate run on one backend is
one third of a result and SHALL NOT be recorded as a pass.

#### Scenario: A backend disagreement fails the gate

- **WHEN** the core suite passes on `interp` and node-`js` but fails or differs on HashLink
- **THEN** the gate exits non-zero
- **AND** the output names which backend diverged and on which assertion

#### Scenario: A single-backend run is not a pass

- **WHEN** a session runs only `haxe build/core-interp.hxml` during feature work
- **THEN** this is a narrow check, not a gate result
- **AND** `tasks/state.json.gates` is not updated from it

### Requirement: The cumulative suite SHALL run repository shape and record integrity first

`./verify.sh` SHALL check repository layout and record integrity before any subsystem gate,
because a misfiled script or a drifted board is cheaper to find than a failing subsystem.

#### Scenario: A drifted score line fails before the tests run

- **WHEN** the derived score line in `DOCS/PARITY.md` disagrees with the rows in its own tables
- **THEN** `./verify.sh` fails at the record-integrity step
- **AND** it does not proceed to compile or test anything

#### Scenario: state.json disagrees with the ledgers

- **WHEN** `tasks/state.json.parity.green` does not equal the count of `GREEN` rows in
  `DOCS/PARITY.md`
- **THEN** the record-integrity gate exits non-zero naming both numbers

### Requirement: No visual gate SHALL be self-certified

An agent SHALL NOT mark a visual or user-owned gate as passed. It may build the surface, serve
it, and stop.

#### Scenario: A surface needs looking at

- **WHEN** a unit produces a surface whose correctness is visual
- **THEN** the agent builds it, starts the server, prints the URL, and stops
- **AND** files a `REVIEW` item in `tasks/state.json.parked`
- **AND** does not record a pass in `tasks/state.json.gates`

### Requirement: A tick SHALL be greppable before it is believed

Before building on any `- [x]` the current session did not watch go green, the session SHALL run
the one-line grep for the symbol named on that task's `Gate:` line.

#### Scenario: A box is fiction

- **WHEN** the grep for a completed task's named symbol returns `0`
- **THEN** the box is un-ticked with the grep output recorded inline
- **AND** the work is not routed around it
