# Story 016: Rebind capture

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rule 11)
**Requirement**: `TR-settings-input-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: In Rebind Capture, Settings & Input takes the first accepted input-down of the family being edited and refuses mouse motion, stick directions, the Steam and Guide buttons, the Windows, Super and Command keys and Print Screen. Keys are bound by physical key code. The display label comes from `OS.get_keycode_string` (platform-specific; on macOS `KEY_META` is "Command"), never stored or parsed back.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (input changed in 4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: A shortcut the OS handles itself (Alt+Tab, Alt+F4, Command+Q) never reaches the game. Which joypad button index the Guide / Steam button reports under SDL3 is not in the local reference; check it here.

**Control Manifest Rules (this layer)**:
- Required: Bind keys by physical key code. Tests drive input by calling `handle_event(event)` directly.
- Forbidden: Never detect a device with `device == 0`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md`, scoped to this story:*

- [ ] **AC-20:** with capture waiting in the keyboard & mouse family, 200 px of mouse motion then G binds the action to G (the motion is ignored).
- [ ] **AC-42:** with capture waiting in the gamepad family, the Guide button then X binds the action to X (the Guide press is ignored and capture keeps waiting).
- [ ] **AC-61:** with capture waiting in keyboard & mouse, the Windows / Super / Command key then Print Screen are both ignored and capture keeps waiting; Left Shift binds to Left Shift alone; on a fresh capture, Ctrl down then E binds to Ctrl and capture ends.
- [ ] **AC-54 (capture part):** the Enter or click that chose the slot is not bound and the next different input is; with capture waiting in the gamepad family, the left stick pushed fully down is ignored; `menu` cancels capture and only `menu` does (Backspace, right click and B are ordinary inputs); the prompts read "Press a key, or Esc to cancel" and "Press a button, or Menu to cancel".

---

## Implementation Notes

*Derived from ADR-0005 Decision 7 and GDD rule 11:*

- `begin_capture(action, family, slot)` sets the Rebind Capture context; an accepted input or `menu` returns to Settings.
- Inputs still held when capture starts are ignored until released.
- A binding is one input, never a combination.
- Conflicts after capture are story 017.

---

## Out of Scope

- Story 017: conflict and Swap
- Story 024: the capture prompt on screen

---

## Files

- src/settings_input/rebind.gd
- src/settings_input/settings_input.gd
- tests/unit/settings_input/settings_input_rebind_capture_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_rebind_capture_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-006-seven-contexts.md`, `story-012-settings-file-load.md`
- Unlocks: `production/epics/settings-input/story-017-conflicts-and-swap.md`, `story-018-clear-unbound-reset.md`
