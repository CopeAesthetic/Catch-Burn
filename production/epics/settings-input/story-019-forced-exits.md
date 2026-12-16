# Story 019: Forced exits (rule 20)

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rule 20; Edge Cases: Rebinding)
**Requirement**: `TR-settings-input-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: A context change is requested by its owner with `set_context`; every change cancels holds. Forced exits (an overnight or a Scene Flow load starting Cutscene / Loading, Turn & Burn, a quit request) close the Phone, Dock Menu or Settings, write the file, and skip the rebinding list's unbound refusal. Scene Flow calls `set_context(&"cutscene_loading")` on accepting a transition (ADR-0007).
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (input changed in 4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: None beyond the context machine.

**Control Manifest Rules (this layer)**:
- Required: Every context change goes through `set_context`, which cancels holds.
- Forbidden: Never write an unconfirmed display change.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md`, scoped to this story:*

- [ ] **AC-58 (fake exit):** on the rebinding list with `interact` unbound on keyboard & mouse and a capture waiting on another row, a forced exit binds nothing from the capture, restores `interact` to E, writes E to the settings file, cancels held actions and sets Cutscene / Loading; the next time Gameplay is on screen one "Some controls were reset" notice names `interact`.
- [ ] **AC-58 (phone part):** with the Phone open, the same exit closes it with no return to its Menu page.
- [ ] **AC-60 (forced-exit part):** during a display countdown, a forced exit restores the previous display mode before the context changes.
- [ ] The steps run in rule 20's order: (1) cancel capture and revert any countdown, (2) cancel holds, (3) restore unbound actions, (4) close Phone / Dock Menu / Settings, (5) write the file.

---

## Implementation Notes

*Derived from GDD rule 20:*

- One entry point (for example `force_exit(next_context)`) that the owners call: Scene Flow on accepting a transition, the quit path, Turn & Burn. The midnight co-op case waits on Day, Night & Sleep and Multiplayer; test with a fake caller.
- On a quit request, Save/Load's save runs after step 5; that is its epic's.
- The display revert comes from story 020's countdown; stub it if this story lands first.

---

## Out of Scope

- Story 020: the countdown itself
- Scene Flow, Day, Night & Sleep, Save/Load epics: calling the forced exit

---

## Files

- src/settings_input/settings_input.gd
- tests/unit/settings_input/settings_input_forced_exit_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_forced_exit_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-007-context-exit-cancels-holds.md`, `story-014-settings-file-write.md`, `story-018-clear-unbound-reset.md`
- Unlocks: None
