# Story 015: `strain_next` action delivery

> **Epic**: Chill Meter & Smoking
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (rule 2, new action)
**Requirement**: `TR-chill-meter-smoking-???` (no registry entry covers the `strain_next` action; the GDD names Settings & Input's owed row)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: `strain_next` is one of the Gameplay context's actions (with `move`, `look`, `fish`, `interact`, `smoke`, `eat`, `phone`, `menu`), captured and delivered only while Gameplay is active; the Phone context delivers none of them. Bindings are Q and gamepad D-pad right by default.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Actions are delivered per the context table.
- Forbidden: none specific to this story.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-29:** with the default bindings, Q, or D-pad right on a gamepad, pressed in the Gameplay context delivers `strain_next`; pressed in the Phone context nothing is delivered. *Waits on the Settings & Input `strain_next` row (owed edit).*

---

## Implementation Notes

- ADR-0005 already lists `strain_next` in the Gameplay row; confirm Settings & Input's GDD and data carry the binding row before starting (`/story-readiness`).
- Test with Settings & Input's real router and a recording Chill fake.

---

## Out of Scope

- Story 004: what Chill does with the action

---

## Files

- tests/integration/chill_meter/chill_meter_strain_next_input_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/chill_meter/chill_meter_strain_next_input_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/chill-meter-smoking/story-004-choosing-a-kind.md`; the Settings & Input epic's binding stories
- Unlocks: None
