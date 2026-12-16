# Story 015: Solo pause: Settings, focus loss, gamepad disconnect

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rule 17; Edge Cases: Devices, Focus, pause and co-op)
**Requirement**: `TR-settings-input-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File (with ADR-0002: Game Composition, Session and Game Time)
**ADR Decision Summary**: The solo `game_time_paused` is ADR-0002's `&"settings"` stop, placed while any of three solo reasons holds (the Settings screen, a window focus loss, a disconnect of the active gamepad) and lifted when none does; never placed in co-op. Focus loss (`NOTIFICATION_APPLICATION_FOCUS_OUT`) and gamepad disconnect (`Input.joy_connection_changed`) also cancel holds. On focus in, the context's mouse mode is applied again. No module needs a pause signal: game time stops through `Session.game_dt`.
**ADR Version**: 2026-12-14 (ADR-0005); 2026-12-14 (ADR-0002)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH — SDL3 gamepads (4.5)
**Engine Notes**: ADR-0005 verification items 4 and 5 are proven here: `Input.joy_connection_changed` fires on disconnect and reconnect under SDL3, and `NOTIFICATION_APPLICATION_FOCUS_OUT` / `_IN` arrive on focus loss — both NOT SOURCEABLE locally. Check on macOS now (manual); Windows is owed until the PC is available. Whether macOS releases mouse capture on focus loss is also not sourceable.

**Control Manifest Rules (this layer)**:
- Required: Settings & Input places the `&"settings"` stop only in solo and never in co-op. Game-time timers use `Session.game_dt`.
- Forbidden: Never use `SceneTree.paused` or `Engine.time_scale` to stop game time.
- Guardrail: Settings & Input ≤ 0.1 ms per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md`, scoped to this story:*

- [ ] **AC-28:** in solo, a fake game-time consumer at 3.0 s remaining still has 3.0 s (± one frame) after Settings is open for 10 s and closed. **AC-59 (pause part):** `game_time_paused` is false in the Phone context and true in Settings in solo.
- [ ] **AC-30 (fake consumer):** in solo with the gamepad active and a fake needle moving, a gamepad disconnect pauses game time and raises "Controller disconnected"; reconnecting, or any keyboard or mouse input, resumes it and the needle continues from the same position.
- [ ] **AC-31:** in solo with "Mute when the window loses focus" on, focus loss while `fish` is held cancels `fish`, stops game time and sets the mute flag; focus return resumes both. With Cast charge Toggle and `fish` not held, focus loss and gamepad disconnect each send exactly one `fish` *cancelled*.
- [ ] With `Session.is_solo()` false, none of the three reasons places the `&"settings"` stop; a gamepad disconnect while keyboard & mouse is active pauses nothing.

---

## Implementation Notes

*Derived from ADR-0005 Decision 8:*

- Keep a set of active pause reasons; place `Session.stop_time(&"settings")` when it becomes non-empty in solo, `resume_time` when it empties.
- Mute is Audio's: this story exposes the focus state as a value (`setting_changed` or a query) for Audio to read; it does not touch buses.
- The "Controller disconnected" text is raised as a state the HUD shows (HUD epic).
- AC-29 and AC-43 (co-op joins and leaves) wait on Multiplayer at Alpha; the solo / co-op switch here is `Session.is_solo()` stubbed.
- Verification items 4 and 5 are recorded as a manual check on macOS in `production/qa/evidence/`.

---

## Out of Scope

- Multiplayer (Alpha): AC-29, AC-43
- Audio epic: muting; HUD epic: the disconnect message
- Reel-in Needle epic: AC-30 rerun with the real needle

---

## Files

- src/settings_input/settings_input.gd
- tests/integration/settings_input/settings_input_solo_pause_test.gd
- production/qa/evidence/settings-input-focus-and-pad-macos.md (manual check of items 4–5)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/settings_input/settings_input_solo_pause_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-006-seven-contexts.md`, `story-007-context-exit-cancels-holds.md`; `production/epics/session-composition/story-003-game-time-and-time-stops.md`
- Unlocks: None
