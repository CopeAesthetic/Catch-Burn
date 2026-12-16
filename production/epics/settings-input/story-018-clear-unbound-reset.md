# Story 018: Clear, no action left unbound, reset, fixed rows

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rules 10, 13, 14)
**Requirement**: `TR-settings-input-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: Conflicts, Clear, no-action-unbound and Reset follow GDD rules 12–14; `clear_binding(action, family, slot)` and `reset_family(family)` are the API.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; this is pure binding-table logic (LOW)
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Settings & Input is the only code that names keys or buttons.
- Forbidden: Never erase an `InputMap` action.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md`, scoped to this story:*

- [ ] **AC-19:** choosing `menu` on the rebinding list starts no capture, and Esc and the Menu button still open the phone's Menu page; `look` and `menu` rows offer no capture and no Clear.
- [ ] **AC-23 / AC-57 (logic part):** with `interact`'s only keyboard binding cleared, leaving the rebinding list is refused, naming `interact` and offering E; with `move: Left`'s only key cleared, it is refused naming "Move: Left" and offering A.
- [ ] **AC-24:** with three keyboard rebinds and one gamepad rebind, confirming "Reset to defaults" for keyboard & mouse restores the keyboard defaults and keeps the gamepad rebind.
- [ ] The rows per family follow rule 10: keyboard `move` has four rows (Up, Down, Left, Right) each with two slots; gamepad has no `move` row; the left stick's `ui_*` secondaries can be cleared and restored to default but never captured as another input.

---

## Implementation Notes

*Derived from GDD rules 10, 13 and 14:*

- Expose a "can leave the list" query returning the first unbound action (or direction) for the family being edited, and a "restore default" command for it. The screen (story 024) refuses back, `menu` and tab changes on it.
- A forced exit skips the refusal (story 019).
- Reset is per family and asks for confirmation; the confirmation dialog is story 024's.

---

## Out of Scope

- Story 019: forced exits restoring unbound actions
- Story 024: the screen, its refusal message and dialogs

---

## Files

- src/settings_input/binding_table.gd
- src/settings_input/rebind.gd
- tests/unit/settings_input/settings_input_clear_reset_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_clear_reset_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-013-binding-repair-on-load.md`, `story-016-rebind-capture.md`
- Unlocks: `production/epics/settings-input/story-019-forced-exits.md`, `story-024-rebinding-screen.md`
