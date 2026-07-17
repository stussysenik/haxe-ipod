## ADDED Requirements

### Requirement: Quantized wheel rotation
Wheel rotation SHALL be tracked via pointer events with pointer capture. The angle is
`atan2(y − cy, x − cx)` about the wheel center; deltas SHALL be normalized to ±180°. A tick
of direction ±1 SHALL fire only when the accumulated delta exceeds 15°, then reset the
anchor angle. The quantizer SHALL live in `src/core` (angle stream in, ticks out).

#### Scenario: Sub-threshold movement is inert
- **WHEN** the pointer rotates 14° clockwise
- **THEN** no tick fires and no click sound plays

#### Scenario: Crossing the ±180° seam
- **WHEN** a drag crosses from +179° to −179°
- **THEN** the delta is treated as +2°, not −358°

### Requirement: Tick feedback
Every wheel tick SHALL play the reference click sound (`click.mp3`, pooled audio element,
rewound before replay). The center button SHALL additionally play a synthesized mechanical
click: 25 ms noise buffer with exponential decay (`exp(−i / (len · 0.12))`), highpass biquad
at 2400 Hz, gain envelope 0.18 exponentially ramping to 0.001.

#### Scenario: Rapid ticks re-trigger
- **WHEN** two ticks fire 50 ms apart
- **THEN** the click sound restarts from 0 both times

### Requirement: Button zones excluded from rotation
Pointer-downs on the center button or the four button targets SHALL NOT start rotation
tracking. The center button press SHALL show the reference press feel: scale to 0.91 with an
80 ms ease-out transition and a brief inset depress overlay.

#### Scenario: Center press does not scroll
- **WHEN** the user presses and wiggles on the center button
- **THEN** no wheel ticks fire and the button visually depresses

### Requirement: Screen-contextual controls
Wheel and buttons SHALL map to intents per screen, matching the reference:
- Menu screen — wheel/Prev/Next cycle the highlighted item (modular wrap); Center selects;
  Play/Pause jumps to Now Playing.
- Now Playing — wheel seeks in 2 s steps; Prev/Next seek −15 s / +15 s; Center toggles edit
  mode; Play/Pause toggles playback; Menu exits edit mode and returns to the menu.

#### Scenario: Wheel seek step
- **WHEN** the Now Playing screen is active at t = 100 s and one clockwise tick fires
- **THEN** currentTime becomes 102 s

#### Scenario: Menu wraps
- **WHEN** the last of the 9 menu items is highlighted and the wheel ticks forward
- **THEN** the first item becomes highlighted

### Requirement: Keyboard access
The wheel SHALL be operable by keyboard: arrow keys cycle/seek, Enter selects, Escape acts
as Menu. Interactive elements SHALL carry ARIA labels; the center control is focusable.

#### Scenario: Keyboard-only navigation
- **WHEN** a keyboard-only user tabs to the device and presses ArrowDown then Enter
- **THEN** the highlight moves one item and the selected screen opens
