## ADDED Requirements

### Requirement: State-driven canvas rendering
A `CanvasRenderer` SHALL draw the complete composed device from an immutable ViewModel onto a
2D canvas at an arbitrary pixel ratio, using the same core geometry, theme, and marquee
outputs as the DOM shell. It SHALL NOT read from the live DOM.

#### Scenario: Resolution independence
- **WHEN** the same ViewModel renders at 1× and 4×
- **THEN** the 4× output is the same composition at 4× the pixel dimensions

### Requirement: Deterministic clip-time rendering
Rendering SHALL accept an explicit clip time `t`; marquee offsets and the progress bar /
timecodes SHALL be computed from `t` via pure core math. Re-rendering the same (state, t)
SHALL produce identical pixels.

#### Scenario: Two renders agree
- **WHEN** frame t = 1.25 s of a plan is rendered twice
- **THEN** the outputs are pixel-identical

#### Scenario: No wall-clock leakage
- **WHEN** the main thread stalls mid-export
- **THEN** subsequent frames still land at their planned clip times (no drift)

### Requirement: WYSIWYG parity with the live shell
The canvas rendering SHALL visually match the DOM shell for identical state. Text overflow
decisions SHALL come from a single measurement source shared by both renderers. Live-only
effects (environmental glare) SHALL be excluded from capture, matching the reference's
export-safe theme.

#### Scenario: Pixel-diff budget
- **WHEN** the E2E suite screenshots the DOM shell and canvas-renders the same state
- **THEN** the perceptual diff is within the spec'd budget (≤ 1.5% differing pixels)
