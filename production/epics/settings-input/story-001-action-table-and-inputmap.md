# Story 001: Action table check and InputMap fill

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md`
**Requirement**: `TR-settings-input-001`, `TR-settings-input-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File (with ADR-0004: Content Data Format for the data pass)
**ADR Decision Summary**: Rule 1's actions live in `res://data/input/actions.json` (name, kind, live contexts, default bindings per family), checked at build step 3 by the static pure `SettingsInput.check_actions(parsed, report)`. At setup the game's own actions are added to `InputMap`, and the events of the navigation `ui_*` actions are erased (never the actions themselves, never the other built-in `ui_*` actions). `project.godot`'s input map holds nothing the game relies on.
**ADR Version**: 2026-12-14 (ADR-0005); 2026-12-14 (ADR-0004)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (input changed in 4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: ADR-0005 verification item 3 is checked here: `InputMap.action_erase_events()` empties a built-in `ui_*` action at run time and `has_action` stays true (verified by the Godot specialist on 4.7.2 macOS; not in the local reference). The engine's own per-action deadzone on stick axes must be 0, so it never stacks with Formula 1 (its default is not in the engine reference; check it here).

**Control Manifest Rules (this layer)**:
- Required: The action table is `data/input/actions.json`, checked at step 3 by `SettingsInput.check_actions()`; `InputMap` is filled from it at setup.
- Required: Every file has `"format": <int>`; ordered lists are JSON arrays; a field declared `int` is checked integral before conversion.
- Forbidden: Never erase an `InputMap` action, nor the events of a built-in `ui_*` action other than the navigation ones Settings & Input replaces.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md` and ADR-0005, scoped to this story:*

- [ ] **AC-2:** with no settings file, the input map holds exactly the 15 actions in rule 1 (`ui_up/down/left/right` counted separately; `eat` and `strain_next` included), each with the rule 1 keyboard & mouse and gamepad defaults as primary and secondary per rule 3, every other secondary empty, and no engine-default binding left (Space is bound to no `ui_*` action).
- [ ] `check_actions` fails, naming file, path and rule in the `DataReport`, on one malformed fixture per rule: a rule 1 action missing or duplicated, an unknown kind, an unknown context, a malformed default binding.
- [ ] After setup the navigation `ui_*` actions (`ui_accept`, `ui_cancel`, `ui_up/down/left/right`, `ui_focus_next/prev`, `ui_page_up/down`, `ui_home`, `ui_end`) have no events and `InputMap.has_action` is still true for each; `ui_text_*`, `ui_cut/copy/paste` and the accessibility actions are untouched (verification item 3).

---

## Implementation Notes

*Derived from ADR-0005 Decision 2:*

- `actions.json` rows: name, kind (button, 2D axis), contexts it is live in, default bindings per family (primary, secondary). Bindings use the plain descriptions of Decision 9 (`{"physical_keycode": 87}`, `{"mouse_button": 2}`, `{"joy_button": 0}`, `{"joy_axis": 5, "sign": 1}`), axis numbers from `JOY_AXIS_*` constants in code, never literals.
- The navigation `ui_*` keys and D-pad bindings live in Settings & Input's own binding table, not in `InputMap` (story 008 drives navigation by pulses).
- A failed check stops the build like any data error (ADR-0004 point 4). Fixtures go under `tests/fixtures/data/`.
- Adding an action is a GDD rule 1 row plus a data row in the same change (rule 2).
- Tests free any `SettingsInput` they build.

---

## Out of Scope

- Story 013: repairing bindings read from the settings file
- Story 021: `Main` running the check at step 3 and building at step 4
- The ADR-0004 `DataReader` / `DataReport` types themselves (Fish Database & Spawn Tables story 001; see Dependencies)

---

## Files

- data/input/actions.json
- src/settings_input/settings_input.gd
- tests/unit/settings_input/settings_input_action_table_test.gd
- tests/fixtures/data/input/ (malformed fixtures)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_action_table_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-001-data-reader-and-report.md`, `story-002-knob-schema.md`
- Unlocks: `production/epics/settings-input/story-002-per-action-state.md`, `story-013-binding-repair-on-load.md`, `story-021-main-wiring.md`
