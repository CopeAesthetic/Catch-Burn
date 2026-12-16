# Story 003: Lure tags, stacking knobs and food amounts

> **Epic**: Gear & Item Database
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/gear-item-database.md` (data rules 4, 8, 11; Tuning Knobs)
**Requirement**: `TR-gear-item-database-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Gear checks lures against Fish DB's closed tag list and `lure_bias_cap`, so it loads only after Fish DB is Ready. Knobs live in `data/tuning/gear_db.json` and a `static func knob_schema() -> KnobSchema` declares their ranges in code; policy `refuse` is the default for content databases.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version; no engine-reference file covers `JSON` or `FileAccess` reading)
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Each system declares `static func knob_schema() -> KnobSchema`; ranges in code, values in `data/tuning/<system>.json`.
- Forbidden: Never clamp, default or repair a failed content check. Never use `CLAMP` under `res://data/`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/gear-item-database.md`, scoped to this story:*

- [ ] **AC-5:** with the fixture Fish Database (tags `bass`, `panfish`, `trout`; `lure_bias_cap` 3), a lure tagged `not_a_tag`, or with a bias of 3.5, fails the check and the report names the lure.
- [ ] **AC-7:** a `pct_floor` of −1.0 or a `pct_cap` of 4 fails the check and the report names the knob; a per-key override pair is held to the same ranges.
- [ ] **Data rule 11:** a food with `munchies` or `hunger` outside 1–100, a beer with `drunk` outside 1–100, a negative `munchies`, or data with no Common-rarity food, fails the check with the item named.

---

## Implementation Notes

- Tags and `lure_bias_cap` come from the Fish DB fixture through an injected reference, never a Fish DB call at run time.
- `GearDB.knob_schema()` covers `pct_floor` (−0.9–0), `pct_cap` (0–3), the two `flat_max` values (0.1–1.0 and 1–4), `gas_mask_factor` (0.25–4) and the per-key override pairs.
- The six per-key overrides (`cast_distance`, `sweet_spot_bonus`, `bite_wait`, `needle_speed`, `green_zone`, `blue_zone`) are data, checked against the same ranges.
- `flat_max` checks (rule 10) are with story 007.

---

## Out of Scope

- Story 007: `flat_max` data rule and its use
- Story 004: states and load order

---

## Files

- src/gear_db/gear_db_check.gd
- src/gear_db/gear_db.gd
- data/tuning/gear_db.json
- tests/unit/gear_db/gear_db_lure_knob_food_checks_test.gd
- tests/fixtures/data/gear_db/

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/gear_db/gear_db_lure_knob_food_checks_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/gear-item-database/story-001-catalogue-ids-ladders-starting-kit.md`, `production/epics/fish-database-spawn-tables/story-002-knob-schema.md`
- Unlocks: `story-004-load-states-order-and-refused-calls.md`, `story-011-lure-tag-and-bias-read.md`
