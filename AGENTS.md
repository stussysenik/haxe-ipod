# haxe-ipod — Agent Entry

This repo runs as a spec-driven factory with two objectives. Read these before acting:

1. `DOCS/THESIS.md` — what this is for, the two loss functions, the bar, the roadmap.
2. `CLAUDE.md` — local working law. If it conflicts with another repo file, it wins.
3. `DOCS/FACTORY.md` — the mechanism: roles, records, queue, gates, sittings.
4. `tasks/state.json`, then `./status.sh`.

The reference implementation is `/Users/s3nik/Desktop/v0-ipod` (React 19 / Next.js 15,
247 commits, 55 living OpenSpec capabilities). It is **read-only ground truth**: measure it,
cite it by path and SHA, never modify it.

## Factory Rules

- Work from disk, not chat. Anything load-bearing is written to its register the same session.
- Keep roles separate: scholar writes readings, teacher writes one change, student implements
  one approved change, user reviews visual gates and promotes decisions.
- `tasks/state.json.next` is for agent-workable units only. User-only work belongs in `parked`
  by sitting: `REVIEW`, `DECIDE`, `SCHOLAR`, `DEVICE`.
- No visual gate is self-certified. Build the surface, serve it, hand the user the URL, stop.
- During feature work run the narrow gate (`haxe build/core-interp.hxml`, ~0.1s). Run
  `make validate` once, at the finished-unit boundary.
- Preserve user work. Never reset, stash, or revert unrelated changes.

## The two ledgers

Every unit feeds both, and a unit that feeds only one has thrown away half its output.

- **`DOCS/PARITY.md`** — fidelity against the reference. Rows are derived from the
  reference's own capability list; a row is `UNPROBED` until a probe program printed exit 0.
- **`DOCS/SUBSTRATE.md`** — what this port teaches Valoric. Every friction, hole, and
  brownfield gap, dated, with a reproduction. A row with no reproduction is an opinion.

## Product Bar

Held beside the reference at the same viewport, the difference must be invisible to a user and
defensible to an engineer. "It's a port" is not a defense — the bar applies to what exists today.
