# factory-queue

## ADDED Requirements

### Requirement: The board SHALL be derived from disk, never stored

`./status.sh` SHALL compute the board by reading `tasks/state.json`, `DOCS/PARITY.md` and
`DOCS/SUBSTRATE.md` at read time. A number the tree already records SHALL NOT be re-typed
anywhere, because a list written twice is a list that drifts.

#### Scenario: The board reflects a ledger edit immediately

- **WHEN** a row in `DOCS/PARITY.md` changes from `RED` to `GREEN`
- **AND** `./status.sh` is run with no other change
- **THEN** the printed parity score reflects the new count

#### Scenario: A hand-edited score is rejected

- **WHEN** a session edits the `<!-- score:begin -->` region of a ledger by hand
- **THEN** the record-integrity gate in `./verify.sh` exits non-zero
- **AND** the correct fix is to change the rows, not the score line

### Requirement: The next queue SHALL hold only agent-closable units

`tasks/state.json.next` SHALL contain only work an agent can complete and gate on its own. It
SHALL NOT contain a question, a request for the user's opinion, or an item awaiting a decision.

#### Scenario: A user-owned item is misfiled

- **WHEN** an item in `next` can only be closed by the user
- **THEN** `./status.sh` prints it under `MISFILED`
- **AND** names the sitting it belongs to

#### Scenario: A session takes one unit and ends

- **WHEN** a session reads `next`
- **THEN** it takes exactly one unit, completes it, records it, and ends
- **AND** it does not start a second unit

### Requirement: User-owned work SHALL be filed by sitting

`tasks/state.json.parked` SHALL group items by the single occasion that can close them. The
registry is closed: `REVIEW` (the user's eyes on a served surface), `DECIDE` (a
`DOCS/DECISIONS.md` promotion), `SCHOLAR` (a source a human must consume), `DEVICE` (something
only the user's machine can run).

A fifth sitting SHALL be added only by a recorded decision.

#### Scenario: The user clears a column, not a change

- **WHEN** the user runs `./status.sh`
- **THEN** open items are grouped by sitting, not by the change they came from
- **AND** one sitting can close items originating in several changes

#### Scenario: An unknown sitting is rejected

- **WHEN** a `parked` item carries a prefix outside the closed registry
- **THEN** the record-integrity gate exits non-zero naming the unknown prefix

### Requirement: A change whose remaining work is all user-owned SHALL be implementation-complete

A change SHALL NOT remain open solely because its last tasks need the user's eyes, device, or
signature. It is archived as implementation-complete and its proof is routed to the owning
sitting.

#### Scenario: Nothing sits at ninety percent

- **WHEN** every unticked task in a change requires a `REVIEW`, `DECIDE`, `SCHOLAR` or `DEVICE`
  sitting
- **THEN** the change is marked implementation-complete
- **AND** its outstanding proofs appear in `parked` under their sittings
- **AND** the board no longer reports it as in-progress work

### Requirement: A session SHALL be resumable from disk alone

A session SHALL leave the tree resumable from disk alone: after its recording step, a successor
that never saw the originating conversation reads `tasks/state.json` and continues without
asking the user anything.

#### Scenario: The recording step is incomplete

- **WHEN** a successor session cannot determine the next unit from `tasks/state.json` alone
- **THEN** the previous session's recording step was incomplete
- **AND** that is a defect in the previous unit, not a question for the user

#### Scenario: A mid-unit discovery is carried

- **WHEN** a session discovers something a later unit must not lose
- **THEN** it is written to `tasks/state.json.carry` before the session ends
- **AND** not left in prose
