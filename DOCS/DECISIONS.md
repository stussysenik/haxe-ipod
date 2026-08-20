# Decisions

Every non-trivial decision, with status, holder, and confidence. Append-only: a reversal is a
status change plus a dated note, never a deletion.

**Status:** `proposed` (Claude's recommendation, awaiting the user) · `contested` (the user
pushed back; dependent artifact text reverted the same turn) · `agreed` (**only the user
promotes to this**).

**Confidence** is Claude's, numeric, on the claim as stated. It is not a vote.

---

### D1 · The reference is the specification, and it is read-only

- **Status:** proposed · **Holder:** user · **Confidence:** 0.95 · **Dated:** 2026-08-01
- `/Users/s3nik/Desktop/v0-ipod` is ground truth. Behavior is correct because it matches a
  measurement taken from the reference, not because it seems right. The reference is never
  modified, and every parity claim cites it by path and SHA.
- **Why:** without a fixed reference, "parity" drifts into "whatever we built", and the
  experiment stops being able to fail.

### D2 · Parity rows are derived from the reference's own capability list

- **Status:** proposed · **Holder:** Claude · **Confidence:** 0.9 · **Dated:** 2026-08-01
- The 54 rows in `DOCS/PARITY.md` are exactly `v0-ipod/openspec/specs/*`. Adding a row is scope
  creep; removing one is the score flattering itself.
- **Why:** the reference already enumerated its own surface across 247 commits. Re-enumerating
  it by hand would produce a list biased toward what is easy in Haxe, which is the one bias
  that would ruin the eval.

### D3 · Is the 3D studio in scope for `1.0.0`?

- **Status:** proposed · **Holder:** user · **Confidence:** 0.4 · **Dated:** 2026-08-01
- Nine of 54 rows sit on `three` + `@react-three/fiber` + `@theatre/core`. Either they are
  ported (a large, possibly foundational amount of work), or they are `OUT` with a recorded
  reason, or the tag waits for them.
- **Recommendation:** keep them in scope but sequence them last (Wave 5), and let the probe on
  `3d-product-fidelity` decide — the verdict is worth more than the guess. Low confidence
  stated honestly: nobody has looked yet.
- **Closes by:** a `DECIDE` sitting, informed by that probe.

### D4 · Two loss functions, both derived from disk, both recorded per session

- **Status:** proposed · **Holder:** Claude · **Confidence:** 0.85 · **Dated:** 2026-08-01
- `L_port = (tokens × attempts) / parity_rows_turned_green` and
  `L_substrate = rows_with_reproduction / rows_total`, written into each `session.log` line.
- **Why:** a metric that is not a query is a feeling. Both numbers are computable from
  `PARITY.md`, `SUBSTRATE.md`, and `state.json` with no self-report.

### D5 · `RED` is a first-class parity verdict

- **Status:** proposed · **Holder:** Claude · **Confidence:** 0.9 · **Dated:** 2026-08-01
- A row moves `UNPROBED → RED → GREEN`. A row that reaches `GREEN` without ever having been
  `RED` is treated as a claim, not a result.
- **Why:** on a 54-row surface the honest early score is "measured and failing", and a ledger
  that only records success gives the next session no map of where the work is.

### D6 · The factory pattern is adopted from `valoric`, with two records added

- **Status:** proposed · **Holder:** user · **Confidence:** 0.8 · **Dated:** 2026-08-01
- Roles, records, the trace, gate rules, and the queue/sittings model come from
  `valoric/DOCS/FACTORY.md`. `DOCS/PARITY.md` and `DOCS/SUBSTRATE.md` are added here because
  this repo has an objective valoric does not: measuring itself against an external reference
  and reporting back.
- **Why:** the pattern is already proven in a Haxe repo with 52 commits under it, and running
  the *same* pattern here is what makes this a fair test of whether it survives brownfield.
- **Deliberately not adopted (yet):** the unattended night runner (`tasks/night.sh`), the
  multi-agent tandem protocol, and the Ruby scripting surface. None has a caller here; a
  subsystem before the thing it serves is real is the refusal named in `CLAUDE.md`.

### D7 · Node and pnpm are test-time only

- **Status:** proposed · **Holder:** Claude · **Confidence:** 0.9 · **Dated:** 2026-08-01
- Playwright and the dev server may use Node. Zero runtime JS dependencies ship in the bundle
  unless a spec delta justifies each one by name.
- **Why:** the shipped bundle's dependency count is one of the few numbers where this port can
  be straightforwardly better than the reference, and it is only true if it is defended from
  the first commit.

### D8 · Two inherited numbers are marked unverified until re-run

- **Status:** proposed · **Holder:** Claude · **Confidence:** 1.0 · **Dated:** 2026-08-01
- "302 assertions green" and "8 of 9 Playwright specs" come from `README.md` dated 2026-07-18
  and were **not** observed this session. They are labelled as inherited in `DOCS/THESIS.md`
  and are replaced by the first unit that watches `make validate` print.
- **Why:** a tick is a claim. Building on a green nobody watched is the failure mode
  `CLAUDE.md` names explicitly, and the honest cost of saying so is one line.
