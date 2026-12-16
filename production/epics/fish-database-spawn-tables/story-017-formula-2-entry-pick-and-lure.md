# Story 017: Formula 2: entry pick and lure bias

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (answer order rule 5; Formula 2)
**Requirement**: `TR-fish-database-spawn-tables-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: `new_entry_bias` and `lure_bias_cap` are `REFUSE` knobs; entries are picked in data order; the roll is pure with the random source passed in.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version); APIs LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Picks run in data order.
- Forbidden: Never let a lure add an entry from a rarity the tier didn't open (Pillar 1).
- Guardrail: 0.1 ms per roll.

---

## Acceptance Criteria

*From GDD `design/gdd/fish-database-spawn-tables.md`, scoped to this story (seeded):*

- [ ] **AC-20:** tier 0 at Lil' Puffin' Pond, only the Pumpkinseed logged, no lure: Yellow Perch and Brown Bullhead each 39–41%, Pumpkinseed 19–21% over 100,000.
- [ ] **AC-21:** the same with `new_entry_bias` 1: each 32.3–34.3%.
- [ ] **AC-22:** tier 2, both Rares logged and only one tagged `trout`, a `trout` lure at bias 3: the tagged Rare 74–76% of 100,000 Rares; bias 10 gives the same (capped at `lure_bias_cap`); bias 0.1 gives 49–51% (floored at 1).
- [ ] **AC-23:** tier 1 with a lure whose tag matches only Rare entries: 10,000 catches include no Rare.

---

## Implementation Notes

- `pick_weight(e) = (new_entry_bias if e unlogged, else 1) × lure_bias(e)`, `lure_bias` clamped to 1…`lure_bias_cap`; chance = weight / sum over the chosen rarity's entries.
- Gear & Item Database sets each lure's bias; here it arrives in the request.

---

## Out of Scope

- Gear & Item Database epic: lure items and their bias

---

## Files

- src/fish_db/spawn_roll.gd
- tests/unit/fish_db/fish_db_entry_pick_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fish_db/fish_db_entry_pick_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-010-catch-request-and-roll-budget.md`
- Unlocks: `production/epics/fish-database-spawn-tables/story-018-formula-4-weight-and-trophies.md`
