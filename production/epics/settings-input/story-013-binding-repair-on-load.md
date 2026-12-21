# Story 013: Binding repair on load

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rule 16; rules 10, 12, 13)
**Requirement**: `TR-settings-input-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: Broken bindings in the settings file are reset, with the "Some controls were reset" notice, never a refusal to start. Bindings are stored as plain descriptions (`{"physical_keycode": 87}`, `{"mouse_button": 2}`, `{"joy_button": 0}`, `{"joy_axis": 5, "sign": 1}`), never as serialised `InputEvent`s.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (input changed in 4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: Keys are bound by physical key code; axis numbers come from `JOY_AXIS_*` constants, never literals.

**Control Manifest Rules (this layer)**:
- Required: Bind keys by physical key code. Bindings are stored as plain descriptions, never serialised `InputEvent`s.
- Forbidden: Never name a key or button outside Settings & Input.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md`, scoped to this story:*

- [ ] **AC-55:** a file with `menu` unbound, `fish` with no keyboard binding, and `interact` and `smoke` both on E loads with `menu` on Esc, `fish` on Space, `interact` on E and `smoke` on F, every other binding as in the file, and one "Some controls were reset" notice.
- [ ] **AC-63:** a file written by a version without a Gameplay action `emote` (default X), holding `interact` custom-bound to X, loads in a version that adds `emote` with `emote` on X, `interact` on E, every other binding as in the file, and one notice naming both.
- [ ] Each of `move`'s four keyboard directions counts as an action of its own for the unbound check (rule 10).

---

## Implementation Notes

*Derived from GDD rule 16:*

- Order per family: `menu` forced back to Esc and the Menu button; an action with no binding gets its default; when two actions that share a context hold the same input, both are reset to their defaults (rule 1's defaults never collide). Every other binding is kept.
- The notice is a pending list of action names; when it shows (next time Gameplay or the main menu is on screen) is the HUD / Main Menu epics' — this story exposes the pending list and clears it when read.
- Test AC-63 with a fixture action table that adds a test-only `emote` row; do not add `emote` to the real `actions.json` (it is Multiplayer's, at Alpha).
- Conflict detection is shared with story 017; write it once, here or there, whichever lands first.

---

## Out of Scope

- Story 017: conflicts during rebinding
- HUD & Catch Banner / Main Menu epics: showing the notice

---

## Files

- src/settings_input/binding_table.gd
- tests/unit/settings_input/settings_input_binding_repair_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_binding_repair_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-001-action-table-and-inputmap.md`, `story-012-settings-file-load.md`
- Unlocks: `production/epics/settings-input/story-018-clear-unbound-reset.md`
