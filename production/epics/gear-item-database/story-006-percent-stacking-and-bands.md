# Story 006: Percent stacking, clamps and per-key bands

> **Epic**: Gear & Item Database
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/gear-item-database.md` (Formula 1: percent part)
**Requirement**: `TR-gear-item-database-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Stat keys and their bands are in `gear.json`; `GearDB.resolve(stat_key, base, loadout)` is a pure function that keeps nothing between calls and reads only its own data and its arguments. Per-key `pct_floor` / `pct_cap` override the global pair.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Compare floats with a tolerance of 0.0001 (GDD AC note), never `==`.

**Control Manifest Rules (this layer)**:
- Required: Dependency injection over singletons; `resolve` reads no module state.
- Forbidden: Never hardcode a band or amount in code.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/gear-item-database.md`, scoped to this story:*

- [ ] **AC-9 and AC-11:** `bite_wait` base 5 with one −15% modifier resolves to 4.25; base 1 with +10% and +15% resolves to 1.25 (added, not 1.265).
- [ ] **AC-12:** base 1 with percents −30%, −25%, −20% resolves to 0.5 (the global floor), and with +60%, +60% to 2.0 (the cap).
- [ ] **AC-37:** with the Baitcaster (+25% `cast_distance`) and a +20% test lure, `cast_distance` base 23 m resolves to 29.9 m (the per-key cap +0.30), never 33.35 m; the Baitcaster alone gives 28.75 m.

---

## Implementation Notes

- Formula: `base × clamp(1 + Σpercent, 1 + pct_floor, 1 + pct_cap)`; flats and factors are stories 007 and 008, but build one function so the order of terms matches Formula 1.
- Per-key overrides exist for six keys (data, story 003).
- Only the loadout's equipped Tackle Box items plus the best owned step of each ladder contribute.

---

## Out of Scope

- Story 007: flats, `flat_max`, floor at zero
- Story 008: factors

---

## Files

- src/gear_db/gear_db.gd
- tests/unit/gear_db/gear_db_resolve_percent_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/gear_db/gear_db_resolve_percent_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/gear-item-database/story-002-stat-keys-modifier-kinds-and-amounts.md`, `story-004-load-states-order-and-refused-calls.md`
- Unlocks: `story-007-flats-flat-max-and-zero-floor.md`, `story-008-factors-smoking-items-and-mask.md`
