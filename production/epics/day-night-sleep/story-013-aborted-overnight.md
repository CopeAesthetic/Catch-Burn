# Story 013: Aborted overnight

> **Epic**: Day, Night & Sleep
> **Status**: Blocked — BLOCKED: GDD Open Question 13 is undecided — when Scene Flow's watchdog aborts a stuck overnight, are the remaining steps re-run (and how, since the handover must never be half-applied), and does a clock still at 24:00 start a second overnight on the next frame? Decide it with the owner (with Scene Flow & Loading and Save/Load), record it in `design/gdd/day-night-sleep.md`, then write the acceptance criteria here.
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/day-night-sleep.md` (States and Transitions: Overnight → Running on abort; Open Question 13)
**Requirement**: `TR-day-night-sleep-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions
**ADR Decision Summary**: A Hold past `hold_cap_s` that is not a load kind is Aborted: revealed in place, logged, `on_ended(player, &"aborted")`, `transition_finished(…, false)`, no message. Scene Flow rolls nothing back and tells the owner. What the owner then does is the GDD's question.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: A transition is `SceneFlow.transition(TransitionRequest)`; Scene Flow never decides an owner's work is done.
- Forbidden: Never place a player outside a transition's Hold.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*To be written from the decision on GDD Open Question 13. Already decided (owner, 2026-11-24): a quit queued during an overnight that ends Aborted exits without saving (Save/Load rule 6).*

- [ ] On `on_ended(&"aborted")`, this module follows the recorded Open Question 13 decision for the remaining steps and the clock at 24:00.
- [ ] A queued quit during an aborted overnight exits without saving.

---

## Implementation Notes

- This is a defect path, never a design path. A silent fake step handler that never finishes drives it in tests.

---

## Out of Scope

- Scene Flow epic: the watchdog itself

---

## Files

- src/day_night_sleep/overnight.gd
- tests/unit/day_night_sleep/day_night_sleep_aborted_overnight_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/day_night_sleep/day_night_sleep_aborted_overnight_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/day-night-sleep/story-007-overnight-handover.md`; a decision on GDD Open Question 13
- Unlocks: None
