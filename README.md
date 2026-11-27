# haxe-ipod

iPod Classic clone whose core compiles unchanged to JS, interp, and HashLink.

**Reviewed 2026-11-27** · 2026-07-18 → 2026-08-20 · 4 commits

- **What it is** — Haxe port of an iPod web clone with OS, click wheel, theming, persistence, and a thin DOM shell
- **Focus** — Test how far compile-everywhere carries a quality-obsessed UI without runtime dependencies
- **Learning outcome** — Prove the same core through 302 assertions on three backends, then drive the shell with Playwright
- **Innovation** — The core never imports `js.html.*`, so geometry, OKLCH color math, and marquee timelines run headless on every target
- **Build** — 33 days, 4 commits

## Screenshots / evidence

![Now-playing screen captured by Playwright](test-results/device-nowplaying.png)

## Run

```bash
make bootstrap
make build
make test
make validate
make lint
make fmt
make help
```

## Details

Haxe 4.3.7, Neko 2.4.1, and HashLink 1.14 install project-locally with no sudo; `make validate` is the binary-truth gate, and one contenteditable timecode test is still open
