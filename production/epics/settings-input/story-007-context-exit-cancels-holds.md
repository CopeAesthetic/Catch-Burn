# Story 007: Leaving a context cancels holds

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rule 7, Edge Cases: Holds and presses)
**Requirement**: `TR-settings-input-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: Every context change cancels held actions (rule 7), including the Toggle-mode `fish` cancel, and clears the frame's `pressed` edges, so an action pressed earlier in a frame whose context then changes is never seen as pressed by a module that ticks later in that frame.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (input changed in 4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: No post-cutoff API beyond the story 002 state machine.

**Control Manifest Rules (this layer)**:
- Required: Every context change goes through `set_context`, which cancels holds.
- Forbidden: Never read button edges in physics code.
- Guardrail: Settings & Input ≤ 0.1 ms per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md` and ADR-0005 Validation Criteria, scoped to this story:*

- [ ] **AC-8:** in Gameplay with `fish` held for 0.5 s, opening the phone sends `fish` *cancelled* and no *released*.
- [ ] **AC-9:** with Space held while Settings closes to Gameplay and kept held for 1 s, no `fish` *pressed* is sent; after Space is released and pressed again, exactly one *pressed* is sent.
- [ ] **AC-50 (logic part):** with Cast charge set to Toggle and `fish` not held, every context exit sends exactly one `fish` *cancelled*; with Cast charge set to Hold and `fish` not held, none is sent.
- [ ] A press followed by a context change in the same frame is not `pressed` when read afterwards in that frame.

---

## Implementation Notes

*Derived from ADR-0005 Decisions 3 and 4 and GDD rule 7:*

- A binding already held when a context begins does not count as pressed until it is released and pressed again (Edge Cases).
- The Toggle-mode cancel reads `value(&"cast_charge")` (story 011). Casting & Tangle ignores a cancel when no charge is under way; that is its epic's.
- Focus loss and gamepad disconnect also cancel holds and send the Toggle-mode cancel; those triggers are story 015, using the same cancel routine.

---

## Out of Scope

- Story 015: cancels caused by focus loss and gamepad disconnect
- Casting & Tangle epic: AC-50's integration part (cancelling the charge)

---

## Files

- src/settings_input/settings_input.gd
- tests/unit/settings_input/settings_input_cancel_holds_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_cancel_holds_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-006-seven-contexts.md`, `story-011-setting-values.md`
- Unlocks: `production/epics/settings-input/story-015-solo-pause.md`, `story-019-forced-exits.md`
