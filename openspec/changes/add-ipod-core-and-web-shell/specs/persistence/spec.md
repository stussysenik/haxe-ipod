## ADDED Requirements

### Requirement: Storage behind a core port
Persistence SHALL go through the core `Storage` interface (string key/value). The web shell
implements it over `localStorage`; core tests use an in-memory fake so snapshot logic is
tested on all targets.

#### Scenario: Core snapshot tests run off-web
- **WHEN** the core suite runs on `interp` and `hl`
- **THEN** snapshot round-trip tests pass using the in-memory Storage fake

### Requirement: Snapshot save/load/reset
The full authored state (metadata, ui/presentation, playback) SHALL save as a versioned
snapshot (`schemaVersion: 2`, mirroring the reference `SongSnapshot`) and restore on boot.
Loading SHALL validate types, clamp ranges via the core normalizer, and fall back to the
seed fixture when the payload is missing or invalid. A reset action SHALL restore defaults.

#### Scenario: Corrupt snapshot falls back
- **WHEN** the stored snapshot is truncated JSON
- **THEN** the app boots with the seed fixture and does not throw

#### Scenario: Round trip
- **WHEN** state is saved, the page reloads, and the snapshot loads
- **THEN** metadata, colors, view mode, screen, and battery match the saved state

### Requirement: Reference-compatible keys
Storage keys SHALL use the reference's `ipodSnapshot` prefix and schema so a snapshot
authored in the original app parses in the port (import compatibility is a stated goal of
the experiment's parity claim). Battery persists clamped to [0.08, 1.0]; the export counter
key is reserved for the export change.

#### Scenario: Original snapshot imports
- **WHEN** a `ipodSnapshotSongSnapshot` value copied from the reference app is present
- **THEN** the port loads it, applying its legacy fallbacks (edge→back, missing bezel→default)
