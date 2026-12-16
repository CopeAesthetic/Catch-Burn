# Story 009: Config knobs and the cast budget

> **Epic**: Interaction (E)
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/interaction.md` (Formula 1 and Reference values; AC-23, AC-24)
**Requirement**: `TR-interaction-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics (with ADR-0004 for knobs)
**ADR Decision Summary**: Interaction's values live in `res://data/tuning/interaction.json`, checked at build step 3 by `Interaction.knob_schema()` (policy `refuse`). The sphere cast is one per local player per step with a budget of 0.1 ms.
**ADR Version**: 2026-12-16 (ADR-0006); 2026-12-14 (ADR-0004)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6)
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Each system declares `knob_schema()`; ranges in code, values in `data/tuning/interaction.json` (policy `refuse`).
- Forbidden: Never write a gameplay value in code; never use `CLAMP` under `res://data/`.
- Guardrail: ≤ 0.1 ms per local player per step on min-spec hardware.

---

## Acceptance Criteria

*From GDD `design/gdd/interaction.md`, scoped to this story:*

- [ ] **AC-23:** a config with `target_radius_m` 0.3 and `reach_m` 1.0 is refused naming `target_radius_m`; `reach_m` 0.5 is refused naming `reach_m`.
- [ ] **AC-24:** one local player on min-spec hardware, profiled for 60 s of walking in the shack, averages under 0.1 ms per physics step (the measured number is recorded in the test).
- [ ] The shipped `interaction.json` passes `knob_schema()` and its names and ranges match the GDD's Formulas and Reference values (`reach_m`, `target_radius_m`, `reach_exit_factor`, `use_lockout_s`, `highlight_strength`, `highlight_fade_s`, `prompt_dim_alpha`, `prompt_y_frac`).

---

## Implementation Notes

- The cross-knob check (`target_radius_m` less than `reach_m` by the GDD's margin) belongs to the schema as a named rule.
- The profile test follows Player Controller story 001's pattern.

---

## Out of Scope

- Main's step 3 pass

---

## Files

- src/interaction/interaction.gd
- data/tuning/interaction.json
- tests/unit/interaction/interaction_knobs_test.gd
- tests/unit/interaction/interaction_budget_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/interaction/interaction_knobs_test.gd` and `tests/unit/interaction/interaction_budget_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interaction/story-001-sphere-cast-and-reach.md`, `production/epics/fish-database-spawn-tables/story-002-knob-schema.md`
- Unlocks: `story-010-main-wiring-and-registrations.md`
