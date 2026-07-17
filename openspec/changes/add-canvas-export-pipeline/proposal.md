# Change: Add Canvas Export Pipeline (PNG / GIF / MP4)

## Why
The reference app's defining feature is exporting the composed device as PNG, animated GIF, or
H.264 MP4. Its implementation is its most complex subsystem (~2.6k LOC `export-utils.ts` plus an
Effect-typed worker pipeline): it clones the live DOM into a detached node, embeds images, applies
a deterministic capture clock, rasterizes via `html-to-image` with an `html2canvas` fallback, and
streams ImageBitmaps to a worker encoding with `gifenc` / WebCodecs + `mp4-muxer`.

The Haxe port can collapse most of that machinery. Because our device is rendered from an
immutable ViewModel (see `add-ipod-core-and-web-shell`), we can add a second renderer that draws
the same ViewModel straight to a canvas at any resolution and any clip time `t` — no DOM cloning,
no rasterization library, no capture-clock retrofit. Determinism falls out of `render(vm(t))`
being a pure function. GIF encoding is ported to pure Haxe in `src/core` (quantization + LZW run
on every target — a concrete compile-everywhere win); only the MP4 path uses browser-native
WebCodecs.

## What Changes
- Add `CanvasRenderer` in `src/web`: draws the device (chrome, screen, wheel, marquee state at
  time `t`) from a ViewModel onto a canvas/OffscreenCanvas at an arbitrary pixel ratio.
- Add pure-Haxe GIF encoder in `src/core/gif/`: median-cut/NeuQuant-class quantization, palette
  application with Floyd–Steinberg dithering, LZW GIF89a writer — tested on interp/node/hl with
  golden byte output.
- Add export pipeline in `src/web/export/`: plan builder (duration, fps, scale, layout), frame
  loop over the deterministic clip clock, Web Worker encoding with ImageBitmap transfer, progress
  + ETA reporting, WebCodecs H.264 + minimal MP4 muxing for MP4, download / Web Share delivery,
  persisted export counter and reference filename scheme.
- Add export dialog UI with a live 1:1 preview rendered by the same `CanvasRenderer`.
- Add Playwright export-download specs mirroring the reference's `export-downloads.spec.ts`.

## Impact
- Affected specs: new `canvas-capture`, new `export-pipeline`; extends `multi-target-core`
  (GIF encoder joins the three-target test matrix)
- Affected code (new): `src/core/gif/**`, `src/web/render/CanvasRenderer.hx`,
  `src/web/export/**` (worker + pipeline + dialog), `test/core/gif/**`, `test/e2e/export.spec.ts`
- Depends on: `add-ipod-core-and-web-shell` (ViewModel, geometry, marquee timeline)
