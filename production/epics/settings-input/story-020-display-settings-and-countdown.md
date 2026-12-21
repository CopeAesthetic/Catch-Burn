# Story 020: Graphics apply and display confirmation countdown

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rule 8: Graphics rows and Display confirmation)
**Requirement**: `TR-settings-input-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: Settings & Input applies Graphics values through `DisplayServer` and `Engine.max_fps`. A display mode or window size change applies at once and starts a 10 s countdown on real time; only a confirmed value is ever written to the settings file.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: ADR-0005 verification item 6 is proven here: `DisplayServer.window_set_mode`, `window_set_vsync_mode` and `Engine.max_fps` apply at run time (NOT SOURCEABLE locally). Retina HiDPI on macOS is an open platform question; note what you observe. Headless tests cannot change a real window: inject the apply calls behind one small interface and check the real calls by hand.

**Control Manifest Rules (this layer)**:
- Required: Write `settings.json.tmp`, then rename; never write an unconfirmed display change.
- Forbidden: Never set `display/window/stretch/mode` away from `disabled` (ADR-0001); never use `scaling_3d_mode` for the world.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md`, scoped to this story:*

- [ ] **AC-14:** in Windowed mode, choosing Fullscreen and not confirming for 10 s returns the window to Windowed with no input.
- [ ] **AC-60 (logic):** with Windowed confirmed, choosing Fullscreen starts the countdown and the file still holds Windowed; a quit request during the countdown leaves Windowed in the file; `menu` reverts and closes the countdown; Keep writes Fullscreen when Settings closes; in solo with game time paused, 10 s of real time with no input reverts; a second display change restarts the countdown at 10 s and a revert returns to the last confirmed mode.
- [ ] VSync and Frame cap (30 / 60 / Unlimited) apply at once through `DisplayServer.window_set_vsync_mode` and `Engine.max_fps` (verification item 6, recorded by hand on macOS).

---

## Implementation Notes

*Derived from ADR-0005 Decision 9 and GDD rule 8:*

- The countdown is a small state machine (pending value, last confirmed value, seconds left) ticked on real time, not `game_dt`. Window focus loss and gamepad disconnect never stop it.
- Story 019 calls its revert on a forced exit; story 014 excludes the pending value from the file.
- The dialog ("Keep these settings? Reverting in 10…", highlight on Revert) is story 023's screen.
- Window size choices come from the display's sizes; Brightness, Vertex wobble and CRT filter are Retro Rendering's (it reads `value()`).

---

## Out of Scope

- Story 023: the countdown dialog
- Retro Rendering epic: Brightness, Vertex wobble, CRT filter

---

## Files

- src/settings_input/display_settings.gd
- tests/integration/settings_input/settings_input_display_countdown_test.gd
- production/qa/evidence/settings-input-display-apply-macos.md (manual check of item 6)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/settings_input/settings_input_display_countdown_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-011-setting-values.md`, `story-014-settings-file-write.md`
- Unlocks: `production/epics/settings-input/story-023-settings-screen.md`
