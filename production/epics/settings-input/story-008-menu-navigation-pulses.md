# Story 008: Menu navigation pulses and repeat

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rule 1 menu navigation, Formula 4)
**Requirement**: `TR-settings-input-001`, `TR-settings-input-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: The navigation `ui_*` actions have no events in `InputMap`, so a raw key or D-pad press never moves GUI focus by itself. Settings & Input consumes only the raw events of its navigation bindings, and only in a menu context; ignores key echo; produces every `ui_*` press itself (from a key, the D-pad, or the left stick past `ui_stick_press` on its stronger axis), repeats held directions after `ui_repeat_delay` every `ui_repeat_interval`, releases before presses within a frame, and feeds each pulse to the GUI as a new `InputEventAction` through `Input.parse_input_event()`. `_input` returns at once for any `InputEventAction`.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH — 4.6 dual focus: `grab_focus()` sets keyboard/gamepad focus only; mouse hover does not move it
**Engine Notes**: ADR-0005 verification item 2: a pulse injected during `_process` of frame N arrives before `_process` of frame N+1 (verified on 4.7.2 macOS); injected during `_input` it reaches GUI focus in the same frame (**not yet verified — check here**). One `InputEventAction` object sent twice in a frame is dropped, so every pulse is a new instance.

**Control Manifest Rules (this layer)**:
- Required: Settings & Input marks handled only its navigation bindings' events, only in a menu context. Every `ui_*` press reaching the GUI is its own new `InputEventAction` pulse; `_input` returns at once for `InputEventAction`; engine key echo is ignored.
- Required: Menus call `grab_focus()` on their first item when they open.
- Forbidden: Never test input with `Input.parse_input_event` (the tests call `handle_event`; only the production pulse path uses `parse_input_event`).

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md` and ADR-0005, scoped to this story:*

- [ ] **AC-52:** with the defaults (dz 0.15, γ 1.5, `ui_stick_press` 0.5, `ui_stick_release` 0.3, `ui_repeat_delay` 0.4 s, `ui_repeat_interval` 0.1 s) in the Settings context: the left stick straight down at raw 0.6 presses no `ui_down`; at 1.0 presses it once; held at 1.0 for 1.05 s in all gives 8 presses; at 0.6 it stays held; at 0.4 it releases; full tilt on the equal down-right diagonal presses only `ui_right`; the Down arrow held 1.05 s with OS key-repeat gives exactly 8 presses; a tuning file with `ui_stick_release` = `ui_stick_press` = 0.5 is refused, naming `ui_stick_release`.
- [ ] **AC-56:** with `ui_right` held from the left stick, moving the stick in one frame to straight down (right 0, down 0.9) releases `ui_right` and presses `ui_down` once in that frame, and `ui_down`'s repeat delay starts from that press.
- [ ] **AC-62:** with `ui_right` held from the stick at s = (0.9, 0), moving to s = (0.5, 0.7) keeps `ui_right` held and repeating with no `ui_down`; moving on to s = (0.25, 0.7) releases `ui_right` and presses `ui_down` once in that frame.
- [ ] One raw navigation key press in a menu context moves GUI focus exactly once (no double move), a non-navigation key and text input reach the GUI untouched, and `ui_accept` / `ui_cancel` never repeat.

---

## Implementation Notes

*Derived from ADR-0005 Decision 5 and GDD Formula 4:*

- The stick direction uses Formula 1's output (story 003); a direction is pressed when its component of s ≥ `ui_stick_press`, its axis is the stronger (a tie goes to horizontal), and no other stick direction is held; released below `ui_stick_release`.
- Repeat timers run on real time: menus run while game time is stopped (ADR-0002 Decision 6).
- The pulse path (`Input.parse_input_event`) is production code; unit tests drive `handle_event` and assert on the pulses produced (record them through an injectable sink), so they do not depend on frame timing.
- The `_input` same-frame half of verification item 2 needs a short scene test with a focused `Control`; record the 4.7.2 result.

---

## Out of Scope

- Story 023: each menu calling `grab_focus()` on its first item
- Story 019: navigation during a forced exit

---

## Files

- src/settings_input/settings_input.gd
- src/settings_input/menu_navigation.gd
- tests/unit/settings_input/settings_input_menu_navigation_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_menu_navigation_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-003-stick-and-trigger-thresholds.md`, `story-006-seven-contexts.md`
- Unlocks: `production/epics/settings-input/story-023-settings-screen.md`
