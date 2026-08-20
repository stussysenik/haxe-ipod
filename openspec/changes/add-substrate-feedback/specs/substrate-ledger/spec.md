# substrate-ledger

## ADDED Requirements

### Requirement: A row SHALL carry a reproduction or it is not a row

Every entry in `DOCS/SUBSTRATE.md` SHALL carry all seven fields — blocked, wanted, reproduction,
workaround, minutes, valoric implication, status — and the reproduction SHALL contain a command
and a version. A row without a reproduction is an opinion with a table around it.

#### Scenario: A field is missing

- **WHEN** the substrate gate parses a row lacking any of the seven fields
- **THEN** it exits non-zero naming the row and the missing field

#### Scenario: A reproduction is prose

- **WHEN** a row's reproduction field contains no command and no version string
- **THEN** the gate exits non-zero
- **AND** the correct fix is to reproduce it, not to reword it

#### Scenario: Minutes are recorded honestly

- **WHEN** a row is written
- **THEN** its minutes field is the wall-clock cost of the friction
- **AND** the value is what makes the ledger arithmetic rather than anecdote

### Requirement: A row SHALL be classified by kind

Every row SHALL carry exactly one kind: `HOLE` (no Haxe equivalent exists and one had to be
written), `FRICTION` (an equivalent exists but the path was long), or `BROWNFIELD` (the workflow
resisted working inside code that already exists).

#### Scenario: A brownfield gap is caught

- **WHEN** a spec cannot be written without first proposing a rewrite of existing code
- **THEN** a `BROWNFIELD` row is written naming the record or step that assumed a blank tree

#### Scenario: A record format assumes a blank repo

- **WHEN** a task, gate or record cannot be applied to the existing tree without restructuring it
- **THEN** a `BROWNFIELD` row is written before the restructuring is proposed

#### Scenario: An empty brownfield column is a measurement failure

- **WHEN** the ledger contains no `BROWNFIELD` rows after three or more units have run
- **THEN** the gate prints `BROWNFIELD column empty — measurement failure until proven otherwise`
- **AND** the next unit either writes one or records an explicit negative finding with evidence

### Requirement: A row SHALL be written the session the friction occurred

A substrate finding SHALL NOT be deferred to a later write-up. The reproduction is only cheap
while the terminal still holds it.

#### Scenario: A session with retries records nothing

- **WHEN** a session's `tasks/session.log` line reports `attempts>1`
- **AND** the session added no substrate row and no explicit negative finding
- **THEN** the record-integrity gate exits non-zero
- **AND** names the session log line

#### Scenario: A negative finding is a valid record

- **WHEN** a session met no friction worth a row
- **THEN** it may record an explicit negative finding naming what it expected to hurt and did not
- **AND** that satisfies the check

### Requirement: A cross-backend divergence SHALL produce a row

A cross-backend divergence SHALL produce a substrate row: when the same core code behaves
differently on `interp`, node-`js` or HashLink, the difference is recorded, because the
compile-everywhere claim is the thesis and its exceptions are the finding.

#### Scenario: HashLink diverges

- **WHEN** a core probe passes on two backends and diverges on the third
- **THEN** a row is written naming the construct that diverged and the backend
- **AND** the kind is `HOLE` when no portable construct exists, `FRICTION` when one does but was
  not obvious

### Requirement: The ledger SHALL export in cost order

`tasks/Substrate.hx --export` SHALL render the ledger grouped by kind and sorted by minutes
descending, producing the single document handed to `/Users/s3nik/Desktop/valoric`.

#### Scenario: The export leads with the expensive findings

- **WHEN** the export runs
- **THEN** within each kind, the highest-minute rows appear first
- **AND** the total minutes per kind is printed, because that total is the claim Valoric is
  making a bet against

#### Scenario: The export excludes unreproduced rows

- **WHEN** a row would fail the reproduction check
- **THEN** it does not appear in the export
- **AND** the export prints the count of rows excluded for that reason

### Requirement: The ledger SHALL NOT grade Valoric

A row's `valoric implication` field SHALL state in one sentence what the substrate would have to
do. It SHALL NOT assess whether Valoric currently does it.

#### Scenario: An implication becomes an assessment

- **WHEN** a row's implication field asserts what Valoric can or cannot do today
- **THEN** the row is rewritten to state the required capability instead
- **AND** the assessment, if wanted, belongs in Valoric's own records
