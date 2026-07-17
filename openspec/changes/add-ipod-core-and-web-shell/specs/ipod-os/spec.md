## ADDED Requirements

### Requirement: Classic OS menu
The menu screen SHALL present the reference's 9 items in order: Music, Videos, Photos,
Podcasts, Extras, Settings, Shuffle Songs, Now Playing, About — as a split-pane (list left,
artwork/about preview right, split ratio ∈ [0.4, 0.7]). The highlighted row SHALL use the
reference gradient `linear-gradient(180deg, #68B5F2, #3189D3)` with white text and a `›`
chevron. Music, Now Playing, and Shuffle Songs SHALL open Now Playing; Settings opens the
toolbox; remaining items show a stub notice.

#### Scenario: Selecting Music
- **WHEN** Music is highlighted and Center is pressed
- **THEN** the Now Playing screen opens with a right-slide entrance of 200 ms

### Requirement: Screen transitions
Menu SHALL enter with a slide-in-from-left over 200 ms; Now Playing with slide-in-from-right
over 200 ms, matching the reference timing.

#### Scenario: Back to menu
- **WHEN** Menu is pressed on Now Playing
- **THEN** the menu screen slides in from the left over 200 ms

### Requirement: Now Playing screen
Now Playing SHALL show: artwork tile, title / artist / album lines, star rating (1–5),
"track N of M", progress bar with elapsed and remaining timecodes, all laid out per the
reference. The status bar SHALL read `RE:MIX` on the menu screen and `Now Playing` on Now
Playing, with a play indicator and an SVG battery whose fill tracks `batteryLevel`.

#### Scenario: Progress readout
- **WHEN** currentTime is 47 s of a 252 s track
- **THEN** elapsed shows `0:47` and remaining shows `-3:25`

### Requirement: Edit mode
Pressing Center on Now Playing SHALL toggle edit mode: title, artist, album, rating,
timecodes, duration, and track numbers become inline-editable; artwork becomes replaceable
via image upload. Pressing Center or Menu again SHALL lock editing. Edits dispatch intents
through the core reducer (with normalization) — never direct DOM state.

#### Scenario: Edit and lock
- **WHEN** edit mode is on, the title is changed, and Center is pressed
- **THEN** the new title persists in the model and fields are no longer editable

### Requirement: Marquee for overflowing text
Title/artist/album lines that overflow their container SHALL marquee with the reference
timing: 16 px/s, 80 px loop gap, 2500 ms start delay, 1500 ms end pause in reset mode,
600 ms stagger between lines; loop mode renders duplicated text for a seamless crawl; edges
fade via a mask. Non-overflowing text SHALL NOT animate. The offset-vs-time function SHALL
be pure core math consumable by any renderer.

#### Scenario: Overflow-only activation
- **WHEN** the title fits its container
- **THEN** it stays static with no mask

#### Scenario: Deterministic timeline
- **WHEN** the marquee offset is computed twice for t = 3.2 s with identical inputs
- **THEN** the offsets are identical

### Requirement: Battery simulation
Battery SHALL support `manual` (fixed level) and `solar` modes; solar drains while playing at
the reference cadence (10 s interval, sensitivity 0.05, floor 0.08). Persisted level is
clamped to [0.08, 1.0].

#### Scenario: Solar floor
- **WHEN** solar drain runs long enough to reach the floor
- **THEN** the level stops at 0.08 and never reaches zero

### Requirement: View modes
The shell SHALL provide four view modes: `flat` (default editing view), `focus` (minimal,
enlarged up to 1.3×), `preview` (marquee playback, editing disabled), and `ascii`
(green-on-black monospace box-drawing rendering of the device at the reference's fixed
character frame). Mode SHALL be part of the model and persisted.

#### Scenario: ASCII mode reflects state
- **WHEN** ascii mode is active and the menu highlight moves
- **THEN** the ASCII rendering updates to show the new highlighted row
