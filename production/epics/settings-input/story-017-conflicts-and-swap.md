# Story 017: Conflicts and swap

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rule 12)
**Requirement**: `TR-settings-input-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: Conflicts, Clear, no-action-unbound and Reset follow GDD rules 12–14. A conflict is the same input on another action that is live in a context the two share; actions that never share a context may share an input.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; this is pure binding-table logic (LOW)
**Engine Notes**: None beyond story 016.

**Control Manifest Rules (this layer)**:
- Required: Exactly one of seven contexts is active; liveness comes from the action table.
- Forbidden: Never name a key or button outside Settings & Input.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md`, scoped to this story:*

- [ ] **AC-21:** with the defaults, rebinding `smoke` to E reports "Also used by interact"; Swap gives `smoke` = E and `interact` = F; Cancel leaves both unchanged.
- [ ] **AC-22:** with the defaults, binding `ui_up` to W reports no conflict and both `move` and `ui_up` keep W.
- [ ] **AC-54 (swap part):** with `interact` on E (primary) and `smoke`'s secondary empty, capturing that secondary as E and choosing Swap gives `smoke`'s secondary E and `interact`'s E slot empty, and the unbound block (story 018) applies if `interact` has no other keyboard binding.

---

## Implementation Notes

*Derived from GDD rule 12:*

- Swap exchanges the two slots: the other action's slot that held the input takes whatever the edited slot held, which may be nothing.
- The conflict test (do two actions share a live context?) reads the contexts from the action table; share one implementation with story 013's load-time check.
- The dialog text and buttons are story 024's screen; this story returns the conflict (other action name) and applies Swap or Cancel.

---

## Out of Scope

- Story 018: the unbound block
- Story 024: the conflict dialog on screen

---

## Files

- src/settings_input/binding_table.gd
- src/settings_input/rebind.gd
- tests/unit/settings_input/settings_input_conflicts_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_conflicts_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-016-rebind-capture.md`
- Unlocks: `production/epics/settings-input/story-024-rebinding-screen.md`
