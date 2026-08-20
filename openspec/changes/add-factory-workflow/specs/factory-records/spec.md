# factory-records

## ADDED Requirements

### Requirement: The record set SHALL be complete and interlocking

The repository SHALL carry eight records, each answering a distinct question, such that any
line of code can be traced backwards to a measurement in the reference implementation.

The eight are: `DOCS/THESIS.md` (what and why), `DOCS/DECISIONS.md` (who decided what),
`DOCS/READINGS.md` (what evidence a claim rests on), `DOCS/PARITY.md` (fidelity, proven),
`DOCS/SUBSTRATE.md` (what this teaches Valoric), `openspec/changes/*/` (what gets built),
`tasks/state.json` (where the build stands), and `tasks/session.log` (what happened, in order).

#### Scenario: A missing record fails the gate

- **WHEN** `./verify.sh` runs and any of the eight records is absent
- **THEN** it prints the name of the missing record and exits non-zero
- **AND** it does not skip the check by absence

#### Scenario: The trace is walkable backwards

- **WHEN** a reader picks any requirement in an active change's `specs/`
- **THEN** the change's `proposal.md` names the `DOCS/DECISIONS.md` entries it depends on
- **AND** each non-obvious claim in the proposal cites a `DOCS/READINGS.md` entry
- **AND** each parity requirement names a path in `/Users/s3nik/Desktop/v0-ipod`

### Requirement: Every commit SHALL carry exactly one new session.log line

The session log SHALL be append-only, one line per completed unit, in the fixed format
`YYYY-MM-DDThh:mm+ZZZZ ROLE summary`, so that narrative maps to diff and diff maps to narrative
with no index to maintain.

The timestamp SHALL be produced by `date "+%Y-%m-%dT%H:%M%z"` on the machine running the
session, never typed from a model's idea of the time and never in another timezone.

#### Scenario: A unit ends with its log line

- **WHEN** a session completes a unit
- **THEN** exactly one line is appended to `tasks/session.log`
- **AND** the line carries `tokens=<n> attempts=<n> parity=<n>`
- **AND** no existing line has been edited or reordered

#### Scenario: A narrative maps back to its diff

- **WHEN** a reader runs `git log -S"<phrase>" -- tasks/session.log`
- **THEN** the commit that phrase describes is returned

### Requirement: A record SHALL be updated the session its fact became true

Direction, verdicts, uncertainty and friction SHALL be written to their register the same
session they arise, dated. Conversation history is assumed lost between sessions; disk is the
only memory.

#### Scenario: A verdict is recorded once and re-read

- **WHEN** a session reaches a verdict about a change being workable, superseded, or blocked
- **THEN** the verdict is written to `DOCS/DECISIONS.md` with its date
- **AND** a later session reads it rather than re-deriving it
- **AND** a later session does not re-raise the settled question with the user

#### Scenario: An uncertainty becomes a tracked row

- **WHEN** a session cannot settle a question
- **THEN** a dated open question is written naming who holds it and the single act that closes it
- **AND** it is not left as prose in the reply

### Requirement: An unread source SHALL carry an explicit caveat

A `DOCS/READINGS.md` entry whose source was not actually consumed SHALL carry a caveat line
naming exactly what was not read and what depends on it.

#### Scenario: An inferred mechanism is labelled

- **WHEN** a `DOCS/PARITY.md` row's `Reference mechanism` cell is inferred from a dependency
  name rather than read from the reference's spec text
- **THEN** the `READINGS.md` entry backing that column carries a caveat saying so
- **AND** the caveat names the act that removes it: reading that row's reference `spec.md`
