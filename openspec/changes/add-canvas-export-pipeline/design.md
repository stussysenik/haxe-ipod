# Design: Canvas Export Pipeline

## Context
Reference flow (measured): `ipod-state/effects.ts` → `export/effect-pipeline.ts` →
`export-encoder.worker.ts`. PNG uses `html-to-image` at `pixelRatio: 4` with an `html2canvas`
fallback; GIF/MP4 clone the DOM, drive it with a capture clock, capture frames as ImageBitmaps,
and encode in a worker (gifenc with Floyd–Steinberg; WebCodecs `VideoEncoder` + `mp4-muxer`,
codec probed from `avc1.42001F…640034`). Delivery: `<a download>` on desktop, Web Share with a
`File` on mobile, filename `ipod-{0001}-{artist}-{title}.{ext}` from a persisted counter.

## Decisions

### D1 — Render-from-state capture, not DOM capture
Export frames come from `CanvasRenderer.draw(viewModelAt(t), ctx, scale)` — the ViewModel
derivation reused from the live app, evaluated at explicit clip time `t`. This deletes the
reference's detached-clone + image-embedding + capture-clock machinery and makes WYSIWYG a
property of the architecture instead of a test target. The export dialog preview uses the same
renderer, so preview ≡ file by construction.

**Trade-off:** the DOM shell and CanvasRenderer must not drift. Mitigation: both consume the
same geometry/theme/marquee outputs from core, and a Playwright spec pixel-compares a DOM
screenshot against a canvas render of the same state within a small diff budget.

### D2 — GIF encoding in pure Haxe core
`src/core/gif/`: color quantization (median-cut; NeuQuant optional later), palette mapping with
Floyd–Steinberg dithering, LZW GIF89a stream writer. Input `haxe.io.Bytes` RGBA frames — no
platform types — so goldens run on interp/node/hl. This is the deliberate showcase of the
compile-everywhere thesis on a real workload. (Reference parity: gifenc also quantizes +
F-S dithers; visual parity matters, not byte-identical output vs gifenc.)

### D3 — MP4 via WebCodecs externs + minimal Haxe muxer
WebCodecs (`VideoEncoder`) has no complete Haxe externs — write minimal typed externs for what
we use (`isConfigSupported`, configure/encode/flush, `EncodedVideoChunk`). Muxing: port a
minimal fragmented-free MP4 (avc1 in mp4a-less video-only track) writer to Haxe
(`src/core/mp4/` if it stays platform-pure, else `src/web`), or vendor `mp4-muxer` behind an
extern if the writer proves > ~600 LOC. Probe candidates and disable MP4 when unsupported,
matching the reference (`probeAnimatedMp4ExportSupport`).

### D4 — Worker pipelining preserved
Keep the reference's concurrency shape: main thread captures ImageBitmaps (transferable,
zero-copy) while the worker encodes. The worker is a second small Haxe `js` compilation unit
(`build/export-worker.hxml`). Progress mapping mirrors the reference: 0.20 → 0.85 capture,
0.85 → 0.95 finalize; ETA from frame-capture velocity.

### D5 — Plan parity
Port the reference quality tiers verbatim (see spec). Frame caps GIF 900 / MP4 10,800;
duration 2–180 s (default 4 s); dimensions forced even for the encoder; layouts `original`
and `ig-story` (9:16 canvas expansion). Motion-blur sub-frame accumulation is OPTIONAL,
flagged, and may land as a follow-up.

## Risks
- **Canvas text metrics** differ from DOM (Helvetica Neue fallback chains) → marquee overflow
  widths must come from one measurement source: the shell measures once and stores text widths
  in the ViewModel, so both renderers agree.
- **WebCodecs availability** varies; the probe-and-disable path is required, and Playwright
  must run the GIF path headless where WebCodecs H.264 may be absent.
- **CSP/canvas taint** with uploaded artwork: artwork is stored as data URLs (reference does
  the same), so canvases stay untainted.

## References
- `/data/v0-ipod/packages/lib/export-utils.ts` (2.6k LOC — the system being replaced)
- `/data/v0-ipod/packages/lib/export/{effect-pipeline,animated-export,capture-clock,mp4-support,motion-blur}.ts`
- `/data/v0-ipod/packages/lib/export/export-encoder.worker.ts`
- `/data/v0-ipod/apps/web/tests/export-downloads.spec.ts`
