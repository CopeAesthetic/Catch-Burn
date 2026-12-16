# Story 007: Config knobs and their ranges

> **Epic**: Shade Sweet Spots
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/shade-sweet-spots.md` (Tuning Knobs)
**Requirement**: `TR-shade-sweet-spots-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Each system declares `static func knob_schema() -> KnobSchema` (ranges in code, values in `res://data/tuning/<system>.json`, policy `refuse`), validated by `Main` at build step 3 and passed to `setup()`. Per-pond overrides are scene data checked against the same ranges.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version; no engine-reference file covers `JSON` or `FileAccess` reading)
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Knob ranges in code, values in `data/tuning/shade.json` (policy `refuse`).
- Forbidden: Never write a knob value in code; never use `CLAMP` under `res://data/`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0004 Decision 5 and the GDD's Tuning Knobs table, scoped to this story:*

- [ ] The shipped `shade.json` passes `knob_schema()` and its defaults read back: `shadow_max_m` 38, `tip_ratio` 0.4, `min_caster_m` 0.5, `edge_epsilon_m` 0.0001, `check_step_h` 0.5, `min_shade_area_m2` 300, `max_shade_distance_m` 45, `max_casters` 128.
- [ ] A value outside its safe range (`shadow_max_m` 70, `tip_ratio` 1.2, `max_casters` 1,000, `edge_epsilon_m` 0.01) fails the load naming the knob; nothing is clamped.
- [ ] The knob names and ranges in the schema match the GDD's table (a test lists both and compares).

---

## Implementation Notes

- The per-caster values (`position`, `h`, `cw`, the dock/shack flag) are scene data, not knobs.
- Story 001 reads knobs as a plain dictionary; this story gives it the validated one.

---

## Out of Scope

- Main's step 3 pass (Fish DB epic story 003)

---

## Files

- src/shade/shade_sweet_spots.gd
- data/tuning/shade.json
- tests/unit/shade/shade_knobs_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/shade/shade_knobs_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-002-knob-schema.md`
- Unlocks: `story-006-pond-coverage-and-caster-budget-checks.md`, `story-011-main-wiring.md`
