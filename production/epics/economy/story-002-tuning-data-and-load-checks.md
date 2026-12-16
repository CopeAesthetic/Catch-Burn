# Story 002: Price data, knob schema and load checks

> **Epic**: Economy
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/economy.md` (Formula 3; Tuning Knobs; Edge Cases, data checks)
**Requirement**: `TR-economy-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Every tuning value lives in `res://data/tuning/<system>.json`; the system declares `static func knob_schema() -> KnobSchema` with name, type and safe range (ranges stay in code), and `Main` checks the file at build step 3 and passes the validated knobs to `setup()`. A bad file refuses the start, naming every broken value; nothing is clamped, defaulted or repaired.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Tuning values come from `data/tuning/<system>.json` via `knobs` in `setup()`; the strain catalogue loads after Fish DB and is checked against its ponds.
- Forbidden: Never open a tuning file from the system itself; never clamp or repair a bad value.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/economy.md`, scoped to this story:*

- [ ] **AC-18:** each of these faults, in its own test on a fixture with only that fault, fails the load naming the knob: (a) a knob outside its range (e.g. `quick_sell_pct` 0.95); (b) a `base_price` or `rarity_price` that does not rise with rarity; (c) a `gram_price` that does not rise with tier; (d) an `area_mult` that falls from one area to the next or is below 1.0; (e) a ladder step costing no more than the one below; (f) an Appraise fee at or above the lowest first-area quick price of its rarity (a Legendary's with `leg_repeat_floor` applied); (g) an `area_mult` with fewer entries than the Fish Database's area list. The shipped data loads.
- [ ] **AC-11:** from the starting data, the Appraise fees are 25, 50, 100, 200 and 500 for Common to Legendary, the same in area index 0 and 7.

---

## Implementation Notes

- Write `data/tuning/economy.json` with the GDD Tuning Knobs starting values; the schema lives on `Economy` as `knob_schema()`.
- Checks (b)–(g) are cross-field rules the schema's per-knob range cannot express: a `check(knobs, fish_db_areas)` in the same class, reporting through the `DataReport`.
- Fee check (f) needs the pricing formulas only as arithmetic on knobs; do not call story 003's pricing.

---

## Out of Scope

- Story 003, 004: using the data to price anything
- Story 006: charging the fee

---

## Files

- src/economy/economy.gd
- src/economy/economy_knobs.gd
- data/tuning/economy.json
- tests/unit/economy/economy_data_checks_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/economy/economy_data_checks_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: the `fish-database-spawn-tables` epic's data reader and area list (a fixture list stands in until it lands)
- Unlocks: `story-003-full-and-quick-price.md`, `story-004-strain-item-and-travel-prices.md`, `story-006-appraise-and-spoiled-display.md`
