# Story 001: Config checks, new record and meter bounds

> **Epic**: Hunger, Munchies & Drunk
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hunger-munchies-drunk.md` (rules 1, 2, 18; Tuning Knobs)
**Requirement**: `TR-hunger-munchies-drunk-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format (with ADR-0002 for per-player state)
**ADR Decision Summary**: Each system declares a knob schema in its own code (name, type, safe range, failure policy) and reads `res://data/tuning/hunger.json` at its build step; a value outside range is refused naming the key and value. Food and beer records are Gear & Item Database content, checked against this system's rules when loaded. Per-player state lives in the module, keyed by player index.
**ADR Version**: 2026-12-14 (ADR-0004); 2026-12-14 (ADR-0002)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Tuning values come from `data/tuning/<system>.json` via `knobs` in `setup()`.
- Forbidden: No gameplay value hardcoded in GDScript.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/hunger-munchies-drunk.md`, scoped to this story:*

- [ ] **AC-1:** a new player record has `phase` Hunger, `hunger` 100, `munchies` 0, `drunk` 0; over a fixed table (or fixed-seed generator) of 1,000 steps of drain, hits (`chill_gain` 0.5 to 480) and eats, after every step `hunger` and `munchies` are each between 0 and 100, `munchies` is 0 in the Hunger phase and `hunger` is 0 in the Munchies phase.
- [ ] **AC-27:** the load is refused, naming the key and the value, for each of: a food with `munchies` 0, `hunger` 0, either 101, or a negative `munchies`; a beer with `drunk` 0 or 101; `hit_munchies_per_chill` below `hit_hunger_per_chill`; `overnight_hunger_floor` 0; and each Tuning Knobs value one step outside its range.

---

## Implementation Notes

- The record is a plain `Dictionary`/small `RefCounted` of four values; the invariant check runs after every mutation in debug builds.
- Food and beer rows are read from the Gear data through its loaded catalogue; use fixtures in tests.

---

## Out of Scope

- Story 002: the drain
- Story 011: the save section

---

## Files

- src/hunger/hunger.gd
- src/hunger/hunger_knob_schema.gd
- data/tuning/hunger.json
- tests/unit/hunger/hunger_record_bounds_test.gd
- tests/unit/hunger/hunger_config_check_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/hunger/hunger_record_bounds_test.gd` and `hunger_config_check_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-002-knob-schema.md` (the shared knob-schema pattern)
- Unlocks: every other story in this epic
