# parity-ledger

## ADDED Requirements

### Requirement: The row set SHALL be derived from the reference

`DOCS/PARITY.md` SHALL contain exactly one row per directory in
`/Users/s3nik/Desktop/v0-ipod/openspec/specs/`, and a gate SHALL enforce the equality in both
directions.

#### Scenario: A row is invented

- **WHEN** `DOCS/PARITY.md` contains a capability name with no matching directory in the
  reference
- **THEN** the parity gate exits non-zero naming the extra row
- **AND** the fix is to remove the row, never to create the directory in the reference

#### Scenario: A row is dropped

- **WHEN** the reference has a capability directory with no matching row
- **THEN** the parity gate exits non-zero naming the missing row
- **AND** the new row is added with verdict `UNPROBED`

#### Scenario: The reference gains a capability

- **WHEN** the reference's `openspec/specs/` grows a directory after this ledger was written
- **THEN** the next gate run fails, the row is added as `UNPROBED`, and the total moves from 54

### Requirement: A verdict SHALL be one of five values with defined meaning

A row's verdict SHALL be exactly one of `UNPROBED`, `RED`, `GREEN`, `WEB-ONLY`, or `OUT`.

`UNPROBED` means no probe has run and is the default — it does not mean "probably fine".
`RED` means a probe ran and the port does not match. `GREEN` means the probe printed exit 0
during the session that recorded it. `WEB-ONLY` means the capability is genuinely browser-bound
and the platform-agnostic core cannot carry it. `OUT` means deliberately not ported.

#### Scenario: GREEN requires an observed run

- **WHEN** a row is set to `GREEN`
- **THEN** its probe printed exit 0 in the same session that edited the row
- **AND** the `Proven` column carries that date and the number the probe printed

#### Scenario: GREEN without a prior RED is a claim

- **WHEN** a row moves directly from `UNPROBED` to `GREEN`
- **THEN** the gate prints a `CLAIM` warning naming the row
- **AND** the unit's write-up states why the probe could not first be made to fail

#### Scenario: OUT requires a decision

- **WHEN** a row is set to `OUT`
- **THEN** it cites a `DOCS/DECISIONS.md` entry with status `agreed`
- **AND** the gate exits non-zero if the cited entry is absent or not `agreed`

#### Scenario: WEB-ONLY is also a substrate finding

- **WHEN** a row is set to `WEB-ONLY`
- **THEN** a corresponding row exists in `DOCS/SUBSTRATE.md` naming what the core could not carry

### Requirement: A row SHALL NOT be narrowed to pass

The scope a row covers SHALL be fixed by the reference capability it names, and SHALL NOT be
reduced in order to turn the verdict green.

#### Scenario: A probe shrinks between runs

- **WHEN** a probe's assertion count or covered surface decreases while its row's verdict improves
- **THEN** this is self-grading and the change is rejected
- **AND** the correct action is to record the narrower probe as a separate, honestly-named row gap

### Requirement: The score SHALL be derived and SHALL be the only reported number

The score line in `DOCS/PARITY.md` SHALL be generated from the tables, and `GREEN / 54` SHALL be
the reported fidelity. `RED`, `WEB-ONLY` and `OUT` are reported alongside but do not count as
fidelity.

#### Scenario: The score is hand-edited

- **WHEN** a session edits the score region directly
- **THEN** the record-integrity gate exits non-zero naming the derived value and the written value

#### Scenario: A partial capability is reported honestly

- **WHEN** a probe covers only part of what its row's reference capability describes
- **THEN** the probe prints a `NOT PROVEN:` line naming the uncovered part
- **AND** that text is recorded in the row, next to the verdict
