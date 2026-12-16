# Story 022: Raw-device scan and frame budget

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rule 1; performance)
**Requirement**: `TR-settings-input-001`, `TR-settings-input-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: Settings & Input reads raw `InputEvent`s in `_input` and is the only code that does; no other module calls `Input.is_action_*`, `Input.get_vector` or names a key or button. Its budget is ≤ 0.1 ms per frame and it adds no frame of delay.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (input changed in 4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: Filter GDScript in ripgrep with `--glob "*.gd"`; `rg --type gdscript` is a hard error. Min-spec hardware is the M1 Mac now and the GTX 1060-class PC when available (platform decision 2026-12-14).

**Control Manifest Rules (this layer)**:
- Forbidden: Never call `Input.is_action_*`, `Input.get_vector`, `Input.get_action_strength` or name a key or button outside Settings & Input.
- Guardrail: Settings & Input ≤ 0.1 ms per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md`, scoped to this story:*

- [ ] **AC-1:** a scripted scan of `src/` for raw device reads (`InputEventKey`, `InputEventMouseButton`, `InputEventMouseMotion`, `InputEventJoypadButton`, `InputEventJoypadMotion`, `is_key_pressed`, `is_mouse_button_pressed`, `is_joy_button_pressed`, `get_joy_axis`, plus `Input.is_action_*`, `Input.get_vector`, `Input.get_action_strength`) outside Settings & Input's files and listed `_gui_input` handlers finds 0 matches, and prints the exempt handlers for review.
- [ ] **AC-41:** in Gameplay at 60 fps on the M1 min-spec Mac with continuous gamepad input, profiled for 60 s, Settings & Input's own processing averages ≤ 0.1 ms per frame, and an input event reaches gameplay in the same frame it arrives.
- [ ] The scan fails on a planted fixture outside `src/settings_input/` that reads `Input.is_action_pressed`.

---

## Implementation Notes

- The scan runs in the test suite (and so in CI), keeping an explicit allow-list of `_gui_input` handlers.
- AC-41 is a profiler check, recorded with numbers in `production/qa/evidence/`; repeat on the Windows PC when it is available. Use a minimal Gameplay scene if the real one is not built yet.
- Watch the scan fail on its planted fixture before trusting it.

---

## Out of Scope

- Every other epic: keeping the scan green as they add code

---

## Files

- tests/integration/settings_input/settings_input_device_scan_test.gd
- tests/fixtures/settings_input/raw_read_fixture.gd
- production/qa/evidence/settings-input-frame-budget.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/settings_input/settings_input_device_scan_test.gd` OR playtest doc (the AC-41 profile is a documented check)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-002-per-action-state.md`, `story-008-menu-navigation-pulses.md`, `story-021-main-wiring.md`
- Unlocks: None
