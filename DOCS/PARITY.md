# Parity Ledger

The fidelity score. One row per capability the reference implementation earned, each with the
mechanism it used, the Haxe verdict, the probe that settles it, and the date the probe printed.

**Reference:** `/Users/s3nik/Desktop/v0-ipod` — React 19 / Next.js 15, 247 commits,
54 living OpenSpec capabilities. Read-only ground truth.

**The row set is derived, not authored.** It is the reference's own
`openspec/specs/` directory, one row per capability. Adding a row that the reference does not
have is scope creep with a table around it; removing one is the score flattering itself.

## How to read a row

| Column | Meaning |
|---|---|
| **Capability** | The reference's own spec name. Grep it in `v0-ipod/openspec/specs/<name>/spec.md`. |
| **Reference mechanism** | What the reference actually used. Names the dependency or the file. |
| **Verdict** | `UNPROBED` → `RED` → `GREEN`. See below. |
| **Probe** | The command that settles this row. Exits non-zero when the port drifts. |
| **Proven** | The date the probe last printed, and the number it printed. |

**Verdicts.**

- `UNPROBED` — no probe has run. The default. Not "probably fine".
- `RED` — a probe ran and the port does not match. **This is progress**: the gap is measured
  instead of suspected.
- `GREEN` — the probe printed exit 0 this session and the row was updated the same session.
  A row that reached `GREEN` without ever having been `RED` is a claim, not a result.
- `WEB-ONLY` — the capability is genuinely browser-bound (e.g. WebCodecs) and the core cannot
  carry it. Legal, but it must say so, and it is a `SUBSTRATE.md` row too.
- `OUT` — deliberately not ported. Requires a `DECISIONS.md` entry with the reason.

**Score:** `GREEN / 54`. Nothing else counts. Recorded in `tasks/state.json.parity` and
rendered by `./status.sh`.

<!-- score:begin -->
**0 GREEN · 0 RED · 0 WEB-ONLY · 0 OUT · 54 UNPROBED — as of 2026-08-01**
<!-- score:end -->

---

## Core model and state

| Capability | Reference mechanism | Verdict | Probe | Proven |
|---|---|---|---|---|
| `state-model` | pure reducer, `packages/lib/ipod-state/` | UNPROBED | — | — |
| `snapshot-state` | serialized snapshot + localStorage | UNPROBED | — | — |
| `portable-customizer-state` | URL/state export of the customizer | UNPROBED | — | — |
| `interaction-models` | `xstate` machines | UNPROBED | — | — |
| `interaction-primitive-boundaries` | primitive/consumer split | UNPROBED | — | — |
| `interaction-robustness` | pointer/touch/keyboard edge handling | UNPROBED | — | — |

## Device and hardware fidelity

| Capability | Reference mechanism | Verdict | Probe | Proven |
|---|---|---|---|---|
| `hardware-presets` | `lib/ipod-classic-presets.ts` + tests | UNPROBED | — | — |
| `historical-fidelity` | `lib/ipod-revision-data.ts` | UNPROBED | — | — |
| `now-playing-ui` | DOM screen, `lib/marquee.ts` | UNPROBED | — | — |
| `album-cover-realism` | artwork treatment + `lib/ipod-assets.ts` | UNPROBED | — | — |
| `default-presentation` | shipped default preset and pose | UNPROBED | — | — |

## Design system

| Capability | Reference mechanism | Verdict | Probe | Proven |
|---|---|---|---|---|
| `design-system-foundation` | `lib/design-system.ts` | UNPROBED | — | — |
| `design-token-bridge` | `design-tokens/` → CSS vars | UNPROBED | — | — |
| `styling-engine` | `@vanilla-extract/css` + `unocss` | UNPROBED | — | — |
| `shadow-dom-design-system` | shadow-root scoped tokens | UNPROBED | — | — |
| `ui-primitive-boundaries` | `components/ui/` primitive contract | UNPROBED | — | — |
| `support-component-architecture` | non-primitive component layering | UNPROBED | — | — |
| `component-library-stories` | Storybook stories per component | UNPROBED | — | — |
| `storybook-design-system` | `storybook` + `vitest` story tests | UNPROBED | — | — |
| `figma-design-bridge` | `figma.config.json`, Code Connect | UNPROBED | — | — |
| `figma-hmr-loop` | Figma → running app loop | UNPROBED | — | — |

## Workbench and surfaces

| Capability | Reference mechanism | Verdict | Probe | Proven |
|---|---|---|---|---|
| `workbench-ui` | the editing surface around the device | UNPROBED | — | — |
| `workbench-responsive-layout` | breakpoint layout of the workbench | UNPROBED | — | — |
| `floating-panel-system` | `react-resizable-panels` + docking | UNPROBED | — | — |
| `command-palette` | `cmdk` | UNPROBED | — | — |
| `surface-mode-switching` | flat / focus / preview / ascii modes | UNPROBED | — | — |
| `stage-keepout-layout` | reserved geometry around the stage | UNPROBED | — | — |
| `mobile-experience` | touch affordances, `vaul` sheets | UNPROBED | — | — |
| `mobile-responsive-layout` | mobile breakpoints | UNPROBED | — | — |
| `browser-navigation` | App Router routes and history | UNPROBED | — | — |
| `shipped-surface-minimalism` | what ships vs what is dev-only | UNPROBED | — | — |

## 3D studio

| Capability | Reference mechanism | Verdict | Probe | Proven |
|---|---|---|---|---|
| `3d-product-fidelity` | `three` + `@react-three/fiber` + `drei` | UNPROBED | — | — |
| `3d-control-surface` | studio controls over the scene | UNPROBED | — | — |
| `3d-studio-presentation` | `@theatre/core` + `@theatre/r3f` poses | UNPROBED | — | — |
| `camera-control-truth` | camera as single source of truth | UNPROBED | — | — |
| `stage-render-performance` | `postprocessing`, frame budget | UNPROBED | — | — |
| `3d-export` | offscreen render → encoder | UNPROBED | — | — |
| `3d-export-proof-cache` | cached proof renders | UNPROBED | — | — |
| `3d-export-proof-panel` | the proof review surface | UNPROBED | — | — |
| `3d-export-provenance` | what produced a given export | UNPROBED | — | — |

## Export pipeline

| Capability | Reference mechanism | Verdict | Probe | Proven |
|---|---|---|---|---|
| `export-surface-architecture` | `lib/export/`, `lib/export-utils.ts` (~2.6k LOC) | UNPROBED | — | — |
| `export-ux` | dialog, progress, ETA, delivery, share | UNPROBED | — | — |

## Content and portfolio

| Capability | Reference mechanism | Verdict | Probe | Proven |
|---|---|---|---|---|
| `content-feed` | `pocketbase` + `lib/feed/` | UNPROBED | — | — |
| `portfolio-content` | authored content model | UNPROBED | — | — |
| `portfolio-os` | the iPod-as-portfolio shell | UNPROBED | — | — |
| `portfolio-surface` | the rendered portfolio surface | UNPROBED | — | — |

## Platform and repository

| Capability | Reference mechanism | Verdict | Probe | Proven |
|---|---|---|---|---|
| `pwa` | `@ducanh2912/next-pwa`, service worker | UNPROBED | — | — |
| `lit-embeddable` | `lit` custom element wrapper | UNPROBED | — | — |
| `effect-boundaries` | `effect` typed error boundaries | UNPROBED | — | — |
| `assembly-architecture` | how the app is composed from parts | UNPROBED | — | — |
| `repository-module-topology` | `packages/` boundaries | UNPROBED | — | — |
| `dependency-policy` | which deps are allowed and why | UNPROBED | — | — |
| `test-topology` | unit / story / E2E split | UNPROBED | — | — |
| `launch-readiness` | the pre-ship gate checklist | UNPROBED | — | — |

---

## Probe order — hypotheses, not verdicts

These are **unproven ordering guesses**, recorded so the next session does not re-derive them.
None of them is a verdict; each becomes one only when its probe prints.

1. **`state-model` and `interaction-models` first.** The existing Haxe tree already has a
   reducer and a wheel quantizer with 302 green assertions on three backends, so these are the
   cheapest rows to move off `UNPROBED` and they calibrate what a probe should look like.
2. **`hardware-presets` and `historical-fidelity` next.** The reference has unit tests for
   both (`lib/ipod-classic-presets.test.ts`), which means a golden-file probe is nearly free —
   port the fixtures, compare the numbers.
3. **`design-token-bridge` early, out of order.** If tokens cannot cross from
   `v0-ipod/design-tokens/` into Haxe as typed data, a large fraction of the visual rows are
   blocked behind it, and that blocking relationship is itself the finding.
4. **`export-surface-architecture` is the deep one.** The reference spends ~2.6k LOC there and
   `add-canvas-export-pipeline` already argues the Haxe version can be structurally smaller by
   rendering a ViewModel instead of cloning DOM. That argument is either the headline result of
   this experiment or its first embarrassment; probe it before believing it.
5. **The 3D block is where the ecosystem question actually lives.** Nine rows depend on `three`
   + `@react-three/fiber` + `@theatre/core`. Whatever is true there dominates the `SUBSTRATE.md`
   output, and a wrong guess about it is the most expensive wrong guess available.

## Rules

- **A row is updated the session its probe prints, or the probe did not happen.**
- **Never widen a row to make it pass.** A probe narrowed to fit the port is self-grading.
- **`WEB-ONLY` and `OUT` are honest verdicts and must be used.** A row forced GREEN by
  redefining it is worse than a row left RED.
- **The score line above is derived** from the table by `./status.sh`. Hand-editing it is
  reporting fiction as state.
