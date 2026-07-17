# Tasks: add-canvas-export-pipeline

## 1. Canvas renderer
- [ ] 1.1 `CanvasRenderer.draw(vm, ctx, scale)`: device chrome (rounded body, chamfer/sheen,
      bezel, gasket), wheel + SVG-equivalent glyphs, screen (status bar, battery, menu,
      now-playing, progress), all from core geometry/theme outputs.
- [ ] 1.2 Time-parameterized rendering: `viewModelAt(t)` applies marquee offsets and
      progress-bar animation for a clip plan.
- [ ] 1.3 Playwright pixel-diff spec: DOM screenshot vs canvas render of identical state
      within diff budget.

## 2. Pure-Haxe GIF encoder (core)
- [ ] 2.1 Median-cut quantizer + Floyd–Steinberg palette application over RGBA `Bytes`.
- [ ] 2.2 LZW GIF89a writer (header, LSD, palette, GCE loop, frames, trailer).
- [ ] 2.3 Golden-byte utest fixtures; suite green on interp, node-js, hl.

## 3. Export pipeline (web)
- [ ] 3.1 Plan builder with reference tiers, caps, even-dimension enforcement, `original` +
      `ig-story` layouts.
- [ ] 3.2 Worker compilation unit + ImageBitmap transfer protocol; GIF encoding in worker
      using the core encoder.
- [ ] 3.3 WebCodecs externs, codec probe, MP4 muxing (Haxe writer or vendored mp4-muxer
      per design D3); disable MP4 gracefully when unsupported.
- [ ] 3.4 PNG export: single-frame canvas render at 4× pixel ratio.
- [ ] 3.5 Progress/ETA mapping, status states (idle → preparing → capturing → encoding →
      finalizing → success | error) surfaced in the model.
- [ ] 3.6 Delivery: desktop `<a download>`, mobile Web Share with File + fallback; filename
      `ipod-{NNNN}-{artist}-{title}.{ext}` with persisted zero-padded counter
      (`ipodSnapshotExportCounter`).

## 4. Export dialog
- [ ] 4.1 Dialog UI: format/tier/duration/layout controls, live preview via `CanvasRenderer`,
      progress + ETA, error surface.

## 5. Validation
- [ ] 5.1 Playwright export-download specs (PNG/GIF/MP4-when-supported), asserting file
      presence, naming, and non-zero duration for animated formats.
- [ ] 5.2 `make validate` green across targets; core GIF suite in the 3-target matrix.
- [ ] 5.3 `openspec validate add-canvas-export-pipeline --strict --no-interactive` passes.
