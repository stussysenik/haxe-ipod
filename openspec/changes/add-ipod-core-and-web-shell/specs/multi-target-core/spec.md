## ADDED Requirements

### Requirement: Target-clean core
`src/core` SHALL contain no platform imports (`js.*`, `hl.*`, `sys.*` beyond pure data) and no
conditional compilation. All platform access SHALL go through core-defined interfaces
(`Clock`, `Storage`, `AudioFx`) implemented in `src/web` (or test fakes).

#### Scenario: Core compiles on non-web targets
- **WHEN** `haxe build/core-interp.hxml` and `haxe build/core-hl.hxml` run
- **THEN** both compile with zero errors and zero target-conditional code in `src/core`

### Requirement: One test suite, three backends
The core utest suite SHALL run on `interp` (eval), node-`js`, and `hl`, from the same test
sources, in `make validate`.

#### Scenario: Identical results across targets
- **WHEN** `make test` runs
- **THEN** the same suite executes on all three targets and all three report the same
  pass count with zero failures

### Requirement: Pure unidirectional state loop
Core state transitions SHALL be a pure function `reduce(model, intent)` over an immutable
`WorkbenchModel`, with every branch returning a normalized copy. Normalization SHALL clamp:
duration ≥ 1; currentTime ∈ [0, duration]; rating ∈ [0, 5]; trackNumber ∈ [1, totalTracks];
batteryLevel ∈ [0, 1]; menuSplit ∈ [0.4, 0.7]. Side effects SHALL be represented as effect
descriptors, never executed inside the reducer.

#### Scenario: Out-of-range intent payloads are clamped
- **WHEN** an intent sets currentTime to 9999 on a 252 s track and rating to 12
- **THEN** the resulting model holds currentTime 252 and rating 5

#### Scenario: Reducer purity
- **WHEN** the same (model, intent) pair is reduced twice
- **THEN** both results are structurally identical and the input model is unmodified

### Requirement: Simulated playback parity
Playback SHALL be simulated: `isPlaying` boolean and a 1000 ms tick advancing `currentTime`
by 1 s, wrapping to 0 after passing `duration` (reference wraps at `duration + 1`). The seed
model SHALL be the reference fixture: "Chamakay" / Blood Orange / Cupid Deluxe, 252 s,
currentTime 47, rating 4, track 2 of 12, default artwork.

#### Scenario: Tick wraps at end of track
- **WHEN** currentTime is at duration and a tick fires while playing
- **THEN** currentTime wraps to the start instead of exceeding duration
