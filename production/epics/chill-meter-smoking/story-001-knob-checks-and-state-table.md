# Story 001: Knob checks and the state/vibrance table

> **Epic**: Chill Meter & Smoking
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (rule 8; Formulas 3 and 4; Tuning Knobs)
**Requirement**: `TR-chill-meter-smoking-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format (with ADR-0002 for the per-player meter)
**ADR Decision Summary**: Each system declares a knob schema in its own code (name, type, safe range, failure policy) and reads `res://data/tuning/chill_meter.json` at its build step; a value outside range is refused naming the knob. Per-player private state (the meter) changes inside its own module.
**ADR Version**: 2026-12-14 (ADR-0004); 2026-12-14 (ADR-0002)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Tuning values come from `data/tuning/<system>.json` via `knobs` in `setup()`.
- Forbidden: No gameplay value hardcoded in GDScript.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-15:** a config with `full_hold_s` 0, or `chill_drain_base` 0, or `yak_rearm_pct` 0 or 100, or `grams_base_mg` flower 701, is refused at load, naming the value.
- [ ] **AC-16:** the meter at 0, 0.01, 24.99, 25, 49.99, 50, 74.99, 75 and 100 gives `chill_state` 0, 1, 1, 2, 2, 3, 3, 4, 4 and `vibrance` 0, 0.15, 0.15, 0.30, 0.30, 0.45, 0.45, 0.60, 0.60; under YAK LOCKED they are 4 and 1.0.

---

## Implementation Notes

- State and vibrance are pure static functions of the meter value and the YAK flag (Formula 4); the module publishes them, it does not recompute at read time.
- The shipped file is `data/tuning/chill_meter.json`; ranges come from the GDD Tuning Knobs table.
- `hit_gap_s` range refusal (0.1 and 2.1) is checked in story 003.

---

## Out of Scope

- Story 006: draining the meter
- Story 014: pushing vibrance to Retro Rendering

---

## Files

- src/chill_meter/chill_meter.gd
- src/chill_meter/chill_knob_schema.gd
- data/tuning/chill_meter.json
- tests/unit/chill_meter/chill_meter_knob_check_test.gd
- tests/unit/chill_meter/chill_meter_state_table_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/chill_meter/chill_meter_knob_check_test.gd` and `chill_meter_state_table_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-002-knob-schema.md` (the shared knob-schema pattern)
- Unlocks: every other story in this epic
