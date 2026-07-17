## ADDED Requirements

### Requirement: Millimeter-derived geometry
Device dimensions SHALL be derived from the Apple engineering constants, not hand-tuned pixels:
body 61.8 × 103.5 mm, screen aperture 52.0 × 39.5 mm with center 24.7 mm from the top, click
wheel Ø 38.0 mm, center button Ø 13.7 mm with center 30.4 mm from the bottom, corner radius
6.4 mm. A pure function `machinedGeometry(shellHeightPx)` SHALL project mm → px via
`px = mm · (shellHeightPx / 103.5)`.

#### Scenario: Reference projection at 580 px
- **WHEN** `machinedGeometry(580)` is evaluated
- **THEN** shell width ≈ 346 px, wheel diameter ≈ 212.9 px, center button ≈ 76.8 px,
  and LCD content frame ≈ 291 × 221 px (each within 0.5 px of the reference values)

### Requirement: Hardware presets
The port SHALL provide the five reference presets — `classic-2007`, `classic-2008`,
`classic-2008-black` (default), `classic-2008-silver` at 580 px shell height, and
`classic-2009` at 620 px — each carrying its finish colors and typography tracking.

#### Scenario: Default preset
- **WHEN** the app boots with no persisted state
- **THEN** the device renders the `classic-2008-black` (Noir) preset at 580 px

### Requirement: Wheel label seating
The four wheel labels (MENU, ⏮, ⏭, ⏯) SHALL sit on one shared radial seat at 0.5 of the
annulus band: `seatPx = ((wheelSize − centerSize) / 2) · 0.5`, giving radial symmetry by
construction. Glyphs SHALL be inline SVG shapes, not icon fonts.

#### Scenario: Labels equidistant
- **WHEN** any preset renders
- **THEN** all four labels' centers are the same distance from the wheel rim and from the
  center button edge

### Requirement: Responsive scaling
The device SHALL render at native px inside a single scale transform fitted to the viewport
with breakpoint reserves; portrait phones SHALL lock to width-derived scale so browser-chrome
height oscillation cannot rescale the device; focus mode MAY scale up to 1.3×.

#### Scenario: Portrait URL-bar oscillation
- **WHEN** the visual viewport height changes on a portrait phone (URL bar show/hide)
- **THEN** the device scale does not change
