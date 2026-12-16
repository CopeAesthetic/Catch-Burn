# Story 011: Drift-off closes menus and cancels holds

> **Epic**: Day, Night & Sleep
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/day-night-sleep.md` (Edge Cases: the phone at midnight; Settings & Input rule 20)
**Requirement**: `TR-day-night-sleep-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions (with ADR-0005 for the forced exit)
**ADR Decision Summary**: On accepting the overnight transition, Scene Flow calls `SettingsInput.set_context(&"cutscene_loading")` (a forced exit, Settings & Input rule 20), which cancels holds and closes the Phone, Dock Menu or Settings with no return to the phone's Menu page.
**ADR Version**: 2026-12-16 (ADR-0007); 2026-12-14 (ADR-0005)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Every context change goes through `set_context`, which cancels holds.
- Forbidden: Never read button edges in physics code.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/day-night-sleep.md`, scoped to this story:*

- [ ] **AC-19 (solo):** with the phone open and `fish` held at midnight, when the clock reaches 24.0 the phone closes and `fish` sends *cancelled*.
- [ ] After the drift-off the context is Cutscene / Loading and returns to Gameplay when the wake's Reveal ends.

---

## Implementation Notes

- This is an integration check across this module, Settings & Input's forced exit (its story 019) and Scene Flow's acceptance; use the real Settings & Input and a fake or real Scene Flow.
- AC-19's co-op half (Settings open in co-op at midnight closes and writes the file) waits on Multiplayer.

---

## Out of Scope

- Settings & Input story 019: the forced-exit steps
- Multiplayer (Alpha): AC-19's co-op half

---

## Files

- tests/integration/day_night_sleep/day_night_sleep_drift_off_menus_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/day_night_sleep/day_night_sleep_drift_off_menus_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/day-night-sleep/story-007-overnight-handover.md`; `production/epics/settings-input/story-019-forced-exits.md`
- Unlocks: None
