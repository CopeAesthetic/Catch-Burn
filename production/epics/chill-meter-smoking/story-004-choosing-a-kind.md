# Story 004: Choosing a kind with `strain_next`

> **Epic**: Chill Meter & Smoking
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (rule 4)
**Requirement**: `TR-chill-meter-smoking-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Chill reads the Cooler's slots from Inventory (a query to an earlier module) and the smoking item from Gear; it changes only its own per-player choice. `strain_next` is an action delivered by Settings & Input in the Gameplay context.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Per-player private state changes inside its own module.
- Forbidden: Never raise a signal for a `strain_next` press that changes nothing.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-5:** with Cooler slots in order Reggie flower, a food, Trout Runtz flower, Reggie flower, Trout Runtz concentrate and the One Hitter, three `strain_next` presses from Reggie choose Trout Runtz flower, Reggie flower, Trout Runtz flower (each kind once, concentrate skipped); with the Dab Rig the only usable kind is Trout Runtz concentrate and a `strain_next` press changes nothing and raises nothing.
- [ ] **AC-6:** with Trout Runtz flower (100 mg) chosen, Reggie in effect and Reggie flower also in the Cooler, one hit that empties Trout Runtz chooses Reggie flower; a `smoke` arriving in the same step as `strain_next` uses the kind chosen after `strain_next`.
- [ ] **AC-33:** at meter 40 with the Dab Rig and Trout Runtz concentrate chosen and Trout Runtz flower also in the Cooler, equipping the One Hitter at the dock leaves the meter at 40 and the chosen kind Trout Runtz flower; a Cooler stack naming a strain id absent from the data is skipped by `strain_next`, never smoked and raises no error.

---

## Implementation Notes

- A "kind" is a strain id plus a form; "usable" means the equipped smoking item accepts the form (Gear's rule).
- Handle `strain_next` before `smoke` within a step (AC-6).

---

## Out of Scope

- Story 015: the action reaching Chill through Settings & Input
- Inventory's slot ordering

---

## Files

- src/chill_meter/chill_meter.gd
- src/chill_meter/kind_choice.gd
- tests/unit/chill_meter/chill_meter_kind_choice_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/chill_meter/chill_meter_kind_choice_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/chill-meter-smoking/story-002-a-hit-gain-weed-and-strain.md`
- Unlocks: None
