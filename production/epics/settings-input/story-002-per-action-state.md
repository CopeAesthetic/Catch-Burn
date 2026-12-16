# Story 002: Per-action state: edges, both families, one player

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md`
**Requirement**: `TR-settings-input-002`, `TR-settings-input-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: Settings & Input keeps its own per-action state from raw events, not `Input`'s: a held flag and this frame's pressed, released and cancelled edges, stamped with `Engine.get_process_frames()` so a press is `pressed` for exactly one `_process` frame. Both device families feed the same action (rule 4). Input is per machine: the actions are the local player's, with no `player` parameter.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (input changed in 4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: Button edges are read only in `_process` time; physics code reads only `held` and `axis`, so a frame with zero or two physics steps never loses or doubles an edge.

**Control Manifest Rules (this layer)**:
- Required: Settings & Input is the only code that reads devices or `InputEvent`s for game purposes. Tests drive input by calling `handle_event(event)` directly.
- Forbidden: Never read button edges in physics code. Never test input with `Input.parse_input_event`.
- Guardrail: Settings & Input ≤ 0.1 ms per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md` and ADR-0005 Validation Criteria, scoped to this story:*

- [ ] **AC-3:** with `fish` bound to Space and the right trigger, when Space goes down, the trigger goes to 1.0, Space comes up, then the trigger goes to 0, exactly one *pressed* is sent (at Space down), `fish` reads held throughout, and exactly one *released* is sent (when the trigger falls below 0.3).
- [ ] **AC-6:** with two gamepads connected in solo, a `fish` press on either reaches the same (local) player as one *pressed*.
- [ ] An injected press gives `pressed` true for exactly one `_process` frame, and `released` / `cancelled` likewise for one frame each.

---

## Implementation Notes

*Derived from ADR-0005 Decisions 3 and 10:*

- `pressed(action)`, `held(action)`, `released(action)`, `cancelled(action)` return the local player's state. `handle_event(event)` is what `_input` forwards to; tests call it directly with constructed `InputEvent`s and never use `Input.parse_input_event` or real devices.
- *Pressed* when any binding goes down, *held* while any is down, *released* when the last comes up (rule 4).
- Liveness by context and the context-change edge clearing are stories 006 and 007; the trigger thresholds are story 003. Use the defaults here and keep the threshold a parameter.
- AC-18 (two presses in one frame) is story 009, blocked on an ADR-0005 API change.
- Free every node the test builds.

---

## Out of Scope

- Story 003: trigger hysteresis and stick response
- Story 006 / 007: context gating and cancelling holds
- Story 009: two presses inside one frame

---

## Files

- src/settings_input/settings_input.gd
- tests/unit/settings_input/settings_input_action_state_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_action_state_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-001-action-table-and-inputmap.md`
- Unlocks: `story-003-stick-and-trigger-thresholds.md`, `story-005-active-device.md`, `story-006-seven-contexts.md`, `story-009-two-presses-one-frame.md` (all in `production/epics/settings-input/`)
