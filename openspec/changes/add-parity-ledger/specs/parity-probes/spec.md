# parity-probes

## ADDED Requirements

### Requirement: A probe SHALL name its reference measurement

Every probe SHALL carry a header comment naming the path in
`/Users/s3nik/Desktop/v0-ipod` it measures against, and the commit SHA where the behavior being
matched is historical rather than current.

#### Scenario: A probe cites its source

- **WHEN** a probe is added under `test/probe/`
- **THEN** its header names the reference path and, where relevant, the SHA
- **AND** the parity gate exits non-zero for any probe file lacking that header

#### Scenario: A behavior is calibration, not architecture

- **WHEN** the port must match a value the reference arrived at through calibration commits
- **THEN** the probe cites the specific commit that set the value
- **AND** the value is not re-derived from first principles

### Requirement: A probe SHALL be the gate for its row

A probe SHALL exit non-zero when the port drifts from the reference measurement, and SHALL print
what it did not prove. It is not an artifact beside the gate; it is the gate.

#### Scenario: A drift fails the probe

- **WHEN** the port's value diverges from the reference measurement beyond the tolerance the
  probe declares
- **THEN** the probe exits non-zero
- **AND** prints the expected value, the actual value, and the tolerance

#### Scenario: A tolerance is declared, never implied

- **WHEN** a probe compares floating-point or timing values
- **THEN** the tolerance is a named constant in the probe with a one-line justification
- **AND** widening it later requires the change that widens it to say so in its proposal

### Requirement: A core probe SHALL run on three backends that agree

A probe over `src/core` SHALL execute on `interp`, node-`js` and HashLink, and SHALL fail when
the three disagree. The row it proves SHALL NOT reach `GREEN` on a single-backend run.

#### Scenario: Backends disagree

- **WHEN** a core probe passes on `interp` and node-`js` but diverges on HashLink
- **THEN** the probe exits non-zero naming the divergent backend and assertion
- **AND** the row stays `RED`
- **AND** a `DOCS/SUBSTRATE.md` row is written, because a cross-backend divergence is a
  substrate finding, not only a bug

### Requirement: Probe execution SHALL be separate from ledger recording

`make probe` SHALL run every probe and print results without writing to `DOCS/PARITY.md`.
Updating the ledger SHALL be a distinct, explicit step.

#### Scenario: A probe run cannot grade itself

- **WHEN** `make probe` completes
- **THEN** `git diff DOCS/PARITY.md` is empty
- **AND** the ledger changes only when the recording step is run deliberately

#### Scenario: Recording without a run is refused

- **WHEN** the recording step runs but no probe output from this session exists
- **THEN** it exits non-zero rather than writing a verdict

### Requirement: The calibration set SHALL define the protocol before the sweep

The first three probes SHALL be `state-model`, `hardware-presets` and `historical-fidelity`, and
no further probes SHALL be written in this change.

#### Scenario: The protocol is proven on three rows

- **WHEN** the three calibration probes have run and their rows are recorded
- **THEN** the change is complete regardless of whether the verdicts are `RED` or `GREEN`
- **AND** the unit's write-up states what the three taught about probe shape

#### Scenario: A red calibration row is not a failure

- **WHEN** a calibration probe prints `RED`
- **THEN** the row is recorded as `RED` with the measured gap
- **AND** the gap becomes a unit in `tasks/state.json.next`
- **AND** the change is not reopened to make it green
