# Story 005: Active device by event class

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rule 5, Formula 4)
**Requirement**: `TR-settings-input-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File (with ADR-0003 for the signal)
**ADR Decision Summary**: Keyboard & mouse becomes active on a key or mouse button press, or mouse motion past `mouse_switch_px` in a frame; gamepad on a pad button, the trigger past `trigger_press`, or a stick past its deadzone. The class of the event decides, never `device == 0`. Any connected gamepad counts as the one gamepad family. A switch announces `active_device_changed(family)`.
**ADR Version**: 2026-12-14 (ADR-0005); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH — post-cutoff API: `InputEvent.DEVICE_ID_MOUSE` / `DEVICE_ID_KEYBOARD` (4.7)
**Engine Notes**: ADR-0005 verification item 1 is proven here: devices are told apart by event class; with 4.7's ids a joypad and the keyboard never collide (sourced: `docs/engine-reference/godot/modules/input.md`).

**Control Manifest Rules (this layer)**:
- Required: Tell devices apart by event class (`InputEventKey`, `InputEventMouse*`, `InputEventJoypad*`).
- Forbidden: Never detect a device with `device == 0`.
- Guardrail: Settings & Input ≤ 0.1 ms per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md` and ADR-0005, scoped to this story:*

- [ ] **AC-4 (logic part):** with keyboard & mouse active and deadzone 0.15, the right stick at length 0.10 does not change the active device; at 0.5 the active device becomes gamepad and `active_device_changed(&"gamepad")` is announced once.
- [ ] **AC-5:** with gamepad active and `mouse_switch_px` = 6, 5 px of mouse motion in one frame keeps gamepad active; 6 px in one frame makes keyboard & mouse active.
- [ ] A joypad event with device id 0 never switches to keyboard & mouse (verification item 1); `binding_label(action)` returns the active family's binding.

---

## Implementation Notes

*Derived from ADR-0005 Decision 6:*

- `active_device() -> StringName` returns `&"keyboard_mouse"` or `&"gamepad"`. Announce through `EventHub.announce_active_device_changed(family)` only on a change.
- Motion is measured from `InputEventMouseMotion.relative`, summed for the frame.
- `binding_label` returns the key name from `OS.get_keycode_string` (never stored or parsed back) or a glyph name for the gamepad. Glyph art and the prompt screenshot of AC-4 are the Interaction / HUD epics'.
- `mouse_switch_px` (2–20, default 6) is a knob in `data/tuning/settings_input.json`.

---

## Out of Scope

- AC-4's prompt screenshot: Interaction and HUD & Catch Banner epics
- Story 015: what a gamepad disconnect does

---

## Files

- src/settings_input/settings_input.gd
- tests/unit/settings_input/settings_input_active_device_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_active_device_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-002-per-action-state.md`, `story-003-stick-and-trigger-thresholds.md`; `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`
- Unlocks: None
