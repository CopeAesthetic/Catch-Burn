# Story 010: Resets and no save section

> **Epic**: Chill Meter & Smoking
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (rule 13)
**Requirement**: `TR-chill-meter-smoking-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership (with ADR-0003 for `day_started`)
**ADR Decision Summary**: Chill Meter & Smoking and Player Controller register no section; a module's state not in a section resets on load, and a session start gets `new_game()` for sections only. Chill resets its meter through its own `day_started` listener and the blackout's wake-in-bed routine.
**ADR Version**: 2026-12-16 (ADR-0008); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW at MVP (nothing touches disk)
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Chill Meter & Smoking registers nothing with SaveRegistry.
- Forbidden: Never write another module's section.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-21:** with YAK LOCKED, the bonus raised and the hold `smoking` up, `day_started` leaves meter 0, state Sober, `yak_locked` false, `yak_blur` off, the flag false, the bonus armed and the hold released; the blackout's wake-in-bed routine gives the same.
- [ ] **AC-22:** with meter 70 under Trout Runtz, using Turn & Burn and loading the save (Repack) gives meter 0 and the bonus armed, and the save holds no section for this system.

---

## Implementation Notes

- At MVP the save is the in-memory snapshot (ADR-0008); assert that the registry's section list has no Chill entry.
- AC-21's second clause is Hunger's blackout calling the shared wake-in-bed routine; use a fake for the call.

---

## Out of Scope

- Hunger's blackout (that epic's stories 007 and 008)
- Disk formats (ADR-0012)

---

## Files

- src/chill_meter/chill_meter.gd
- tests/integration/chill_meter/chill_meter_reset_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/chill_meter/chill_meter_reset_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/chill-meter-smoking/story-007-the-full-window-and-yak-locked.md`, `story-008-yak-bonus-raised-or-withheld.md`, `production/epics/save-load/story-001-section-registration.md`
- Unlocks: None
