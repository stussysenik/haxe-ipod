## ADDED Requirements

### Requirement: Seven independent color zones
Theming SHALL cover the reference's seven zones independently: case (skin), background,
wheel ring, center button, back shell, edge/rim, and bezel. The gasket color SHALL be
derived from the case color (port `deriveGasketColor`), not user-set.

#### Scenario: Case change leaves background alone
- **WHEN** the case color changes
- **THEN** the background color is unchanged and the gasket rederives from the new case

### Requirement: Reference palettes
The color toolbox SHALL offer: the 138-tone grey system — 6 undertone families (Neutral,
Warm, Cool, Greige, Sage, Lavender) × 23 perceptual lightness stops generated in OKLCH —
the 9 Apple finishes, and a free hex input validated against `^#(?:[0-9a-f]{3}){1,2}$`.
Palette generation and color-difference math (CIEDE2000, family threshold ΔE ≤ 15) SHALL
live in `src/core` with golden tests against reference-sampled values.

#### Scenario: Grey family integrity
- **WHEN** the Sage family is generated
- **THEN** it yields exactly 23 stops, monotonically ordered in lightness, each within
  ΔE ≤ 15 of the family undertone

#### Scenario: Invalid hex rejected
- **WHEN** `#12345` is entered
- **THEN** the input is rejected and the zone color is unchanged

### Requirement: Recent color history
Each zone SHALL keep a persisted "Recent Custom" history capped at 6, most recent first,
deduplicated.

#### Scenario: History cap
- **WHEN** a 7th distinct custom color is applied to the case
- **THEN** the oldest entry drops and the list holds 6

### Requirement: Live preview
Color changes SHALL apply immediately across every view mode from the single model — one
source of truth, no per-mode color state.

#### Scenario: Change visible in ascii mode
- **WHEN** the background color changes while ascii mode is active
- **THEN** the ascii view's backdrop updates without a reload
