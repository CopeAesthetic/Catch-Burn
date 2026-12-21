# Story 011: Save section and the guest catch-up

> **Epic**: Hunger, Munchies & Drunk
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hunger-munchies-drunk.md` (rules 14, 15, 17)
**Requirement**: `TR-hunger-munchies-drunk-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership
**ADR Decision Summary**: A module registers one `SectionDef` per scope in its own `setup`: name `hunger`, scope PLAYER, version from 1, bound-method `to_plain`/`from_plain`/`new_game` (player first), `budget_bytes` from the 2 KB share, and `catch_up` with `catch_up_step` 4. When a guest record is restored and the save's `day_number` exceeds its `left_day`, the registry runs each `catch_up(player)` once, ordered by step (1 then 4). Values are plain and clamped on load.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW at MVP (nothing touches disk)
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Hunger registers its section in `setup` from the 2 KB share; its catch-up is step 4. Callables are bound methods.
- Forbidden: Never register a lambda. Never write another module's section.
- Guardrail: the section stays within `budget_bytes`.

---

## Acceptance Criteria

*From GDD `design/gdd/hunger-munchies-drunk.md`, scoped to this story:*

- [ ] **AC-23:** Maxed with `drunk` 40, saved and loaded, has every value equal and raises no event; a saved `munchies` of 140 loads as 100; the Hunger phase with `munchies` 30 loads with `munchies` 0; a missing field takes a new record's value; a save with no section gives a new record's values and no top-up; Turn & Burn while Maxed reloads Maxed.
- [ ] **AC-32:** an absent guest record in the Munchies phase at `munchies` 40 and `drunk` 20, after three overnights without them, is unchanged; restored with a catch-up it has `munchies` 52 (one night, not 76), `drunk` 0 and the fridge holds the morning top-up, with no event raised.

---

## Implementation Notes

- The catch-up reuses story 009's charge and story 010's top-up once, whatever the nights missed.
- Assert that Inventory's catch-up (step 1) runs before this step 4 via the registry's order test (ADR-0008 mitigation).

---

## Out of Scope

- Disk format (ADR-0012)
- Multiplayer's guest join flow (Alpha)

---

## Files

- src/hunger/hunger.gd
- src/hunger/hunger_section.gd
- tests/unit/hunger/hunger_save_section_test.gd
- tests/unit/hunger/hunger_catch_up_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/hunger/hunger_save_section_test.gd` and `hunger_catch_up_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hunger-munchies-drunk/story-009-overnight-charge.md`, `production/epics/save-load/story-001-section-registration.md`
- Unlocks: None
