# Story 009: Two presses in one frame both delivered

> **Epic**: Settings & Input
> **Status**: Blocked — BLOCKED: ADR-0005's `pressed(action)` is one bool per `_process` frame, so it cannot deliver two presses that arrive inside one frame (AC-18). Amend ADR-0005's Key Interfaces first (for example a press count per frame), then point this story's ADR Version at the amended date. `/create-stories` never rewrites an existing story; edit this one when the ADR changes.
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (Edge Cases: "If the player presses faster than the frame rate")
**Requirement**: `TR-settings-input-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: Edges are stamped with the process frame so a press is `pressed` for exactly one `_process` frame. The GDD requires one *pressed* per press event, not per frame, so no press in a tangle mash is lost or merged. The ADR's API does not yet say how a second press in the same frame reaches the reader.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (input changed in 4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: Godot accumulates input events per frame by default (`use_accumulated_input`); button events are not merged, so both presses do reach `_input`.

**Control Manifest Rules (this layer)**:
- Required: Button edges are read only in `_process` time.
- Forbidden: Never read button edges in physics code.
- Guardrail: Settings & Input ≤ 0.1 ms per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md`, scoped to this story:*

- [ ] **AC-18:** given a fake consumer, when two `fish` presses arrive inside one frame, two *pressed* are delivered, none dropped or merged.
- [ ] A consumer that only checks `pressed(&"fish")` still sees `true` exactly once that frame (no change for single-press readers).

---

## Implementation Notes

- Implement only after ADR-0005 states the API. How a tangle counts the presses is Casting & Tangle's (its AC-45).

---

## Out of Scope

- Casting & Tangle epic: counting tangle presses

---

## Files

- src/settings_input/settings_input.gd
- tests/unit/settings_input/settings_input_press_count_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_press_count_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-002-per-action-state.md`; an ADR-0005 amendment
- Unlocks: None
