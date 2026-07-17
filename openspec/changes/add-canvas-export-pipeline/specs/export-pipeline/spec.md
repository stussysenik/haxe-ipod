## ADDED Requirements

### Requirement: Export formats
The app SHALL export PNG (single frame at 4× pixel ratio), animated GIF, and H.264 MP4.
MP4 availability SHALL be probed via WebCodecs `isConfigSupported` over the reference AVC
candidate list (`avc1.42001F` … `avc1.640034`) and the option disabled when unsupported.

#### Scenario: MP4 unsupported
- **WHEN** no AVC candidate passes the probe
- **THEN** the MP4 option is disabled with an explanatory hint; PNG and GIF remain available

### Requirement: Pure-Haxe GIF encoding
GIF encoding (quantization, Floyd–Steinberg dithering, LZW GIF89a writing) SHALL be
implemented in `src/core` over platform-free byte buffers and covered by golden-byte tests
in the three-target matrix.

#### Scenario: Encoder runs off-web
- **WHEN** the GIF golden suite runs on interp and hl
- **THEN** encoded bytes match the goldens exactly

### Requirement: Quality tiers and plan limits
Animated exports SHALL offer the reference tiers —
GIF: standard 10 fps × 1.5, pro 12 fps × 2.5, cinema 16 fps × 3.0;
MP4: standard 12 fps 12 Mbps × 2.0, pro 30 fps 50 Mbps × 3.375, cinema 60 fps 90 Mbps × 3.0 —
with duration 2–180 s (default 4 s), frame caps 900 (GIF) / 10,800 (MP4), even-forced capture
dimensions, and layouts `original` and `ig-story` (9:16).

#### Scenario: Frame cap enforcement
- **WHEN** a 180 s cinema GIF plan would exceed 900 frames
- **THEN** the plan clamps to 900 frames and the UI reflects the effective rate

### Requirement: Concurrent capture and encode
Frame capture (main thread) and encoding (Web Worker) SHALL run concurrently with
ImageBitmap transfer (zero-copy). Export progress SHALL map capture to 0.20–0.85 and
finalize to 0.85–0.95, with a live ETA derived from frame-capture velocity. Export status
(idle / preparing / capturing / encoding / finalizing / success / error) SHALL live in the
core model.

#### Scenario: UI stays responsive
- **WHEN** a cinema-tier export runs
- **THEN** the wheel remains interactive and progress + ETA update continuously

### Requirement: Preview equals file
The export dialog preview SHALL be rendered by the same CanvasRenderer and plan as the final
file, at the same clip timing.

#### Scenario: Marquee position match
- **WHEN** the preview shows the marquee at clip time t
- **THEN** the exported frame at t shows the identical marquee offset

### Requirement: Delivery and naming
Exports SHALL download via a synthetic anchor on desktop and Web Share (with File) on
mobile, falling back to download on share failure. Filenames SHALL follow
`ipod-{NNNN}-{artist}-{title}.{ext}` with a zero-padded counter persisted under
`ipodSnapshotExportCounter`, slugified from metadata.

#### Scenario: Counter increments
- **WHEN** two exports run in sequence
- **THEN** their filenames carry consecutive zero-padded counters

#### Scenario: Share fallback
- **WHEN** `navigator.share` rejects on mobile
- **THEN** the file is delivered via download instead
