# Story 002: Tuning file and knob schema

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (Formulas; Reference values)
**Requirement**: `TR-player-controller-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics (with ADR-0004 for knobs)
**ADR Decision Summary**: Every value in Player Controller's Formulas and Reference values lives in `res://data/tuning/player_controller.json`, checked at build step 3 by `PlayerController.knob_schema()` (policy `refuse`). Markers and the water height come from the scene, never from data or code.
**ADR Version**: 2026-12-16 (ADR-0006); 2026-12-14 (ADR-0004)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Each system declares `static func knob_schema() -> KnobSchema`; ranges in code, values in `data/tuning/<system>.json`. Player Controller's values live in `data/tuning/player_controller.json` (policy `refuse`).
- Forbidden: Never write a gameplay value in code. Never use `CLAMP` under `res://data/`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0004 Decision 5, ADR-0006 Decision 9 and the GDD's Reference values and Tuning Knobs, scoped to this story:*

- [ ] The shipped `player_controller.json` passes `knob_schema()` and every default in the GDD's Reference values table (eye heights, capsule radius, `step_height_m`, `floor_max_angle_deg` 40, `kayak_radius_m` 0.8, `stuck_timeout_s` 2.0, `placeholder_fade_s` 0.5) reads back unchanged.
- [ ] A value outside its range (`floor_max_angle_deg` 60, `kayak_radius_m` 2.0, `placeholder_fade_s` 0) or a missing knob fails the load with the knob named; nothing is clamped.
- [ ] The knob names and ranges in `knob_schema()` match the GDD's Reference values and Tuning Knobs tables (a test lists both and compares).

---

## Implementation Notes

- The formula knobs (`walk_speed`, `walk_accel_time`, `pitch_min`/`pitch_max`, `head_turn_max_deg`, `kayak_turn_rate_deg`, `reverse_ratio`, `line_out_response_mult`, `berth_radius_m`, `berth_max_speed_mps`, `berth_exit_factor`, `tip_resistance_base`, `capsize_duration_s`, `capsize_grace_s`, `bump_velocity_cap_mps`, `sway_scale`, `bed_yaw_max_deg`, `bed_pitch_min`/`bed_pitch_max`) are read from the GDD Tuning Knobs table by the implementer; this story declares them all so later stories only read them.
- `Main` passes the validated knobs to `setup()`; the module never opens the file.

---

## Out of Scope

- Main's step 3 pass (Fish DB epic story 003 builds it; story 020 here adds this system's setup)

---

## Files

- src/player_controller/player_controller.gd
- data/tuning/player_controller.json
- tests/unit/player_controller/player_controller_knobs_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/player_controller/player_controller_knobs_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-001-bodies-layers-and-physics-budget.md`, `production/epics/fish-database-spawn-tables/story-002-knob-schema.md`
- Unlocks: `story-003-walk-velocity.md`, `story-009-kayak-speed-and-drag.md`
