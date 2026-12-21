# Story 006: Seven contexts and the transition table

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rule 6, States and Transitions)
**Requirement**: `TR-settings-input-003`, `TR-settings-input-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File (with ADR-0003 for `input_context_changed`)
**ADR Decision Summary**: Exactly one of seven contexts is active: Main Menu, Gameplay, Phone, Dock Menu (added by ADR-0005; `phone` not live), Settings, Rebind Capture, Cutscene / Loading. A change is requested by its owner with `set_context(context)`; a change not in the transition table is refused. Every change sets the mouse mode for the row and announces `input_context_changed(context)`. Input for an action not live in the current context is dropped; edges are also checked for liveness when read.
**ADR Version**: 2026-12-14 (ADR-0005); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (input changed in 4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: When a context with no menu is entered (Gameplay), `get_viewport().gui_release_focus()` is called so a hidden control cannot keep focus.

**Control Manifest Rules (this layer)**:
- Required: Exactly one of seven contexts is active; every change goes through `set_context`. Smoke & Tackle and Stash use `dock_menu`.
- Forbidden: Never call `Input.is_action_*` outside Settings & Input.
- Guardrail: Settings & Input ≤ 0.1 ms per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md` and ADR-0005, scoped to this story:*

- [ ] **AC-7:** in the Phone context, Space, F, E, R, Q, W A S D and mouse motion deliver no `fish`, `smoke`, `interact`, `eat`, `strain_next`, `move` or `look` to gameplay, and `ui_accept` on Enter is delivered.
- [ ] **AC-59 (context part):** after any context change, `context()` returns the new context and `input_context_changed` is announced exactly once.
- [ ] `set_context` returns false (and a debug build asserts) for a change not in the transition table, for example Dock Menu → Settings; in Dock Menu, `fish` and `phone` are not live and `ui_*` and `menu` are.
- [ ] Each context sets the row's mouse mode on keyboard & mouse (shown, captured or hidden), and entering Gameplay releases GUI focus.

---

## Implementation Notes

*Derived from ADR-0005 Decisions 3 and 4:*

- Context ids: `&"main_menu"`, `&"gameplay"`, `&"phone"`, `&"dock_menu"`, `&"settings"`, `&"rebind_capture"`, `&"cutscene_loading"`. The live actions per context come from `actions.json` (story 001); the transition table is a closed rule table in code (ADR-0005's table plus the GDD's).
- `pressed`, `released` and `cancelled` return true only for an action live in the current context.
- Cancelling holds on a change is story 007; the `game_time_paused` part of AC-59 is story 015.
- Cutscene / Loading keeps `interact` held live for a skippable cutscene (Scene Flow rule 8).

---

## Out of Scope

- Story 007: cancelling holds on a change
- Story 015: `game_time_paused`
- Inventory & Storage epic: opening Dock Menu (its AC-20 integration)

---

## Files

- src/settings_input/settings_input.gd
- tests/unit/settings_input/settings_input_contexts_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_contexts_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-002-per-action-state.md`; `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`
- Unlocks: `production/epics/settings-input/story-007-context-exit-cancels-holds.md`, `story-008-menu-navigation-pulses.md`, `story-015-solo-pause.md`
