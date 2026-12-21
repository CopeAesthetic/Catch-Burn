# Story 008: Wake in bed and the blackout wake

> **Epic**: Day, Night & Sleep
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/day-night-sleep.md` (rule 9)
**Requirement**: `TR-day-night-sleep-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (with ADR-0007 for the transition and wake points)
**ADR Decision Summary**: `wake_in_bed(player, reason)` with reason `&"overnight"` or `&"blackout"` is a direct call (it changes per-player state). Player Controller registers its `place` with this module (`register_wake_placer(placer)`, `(player: int, point: Transform3D) -> void`); the wake point comes from the current area (`current_area().wake_point(player)`). `woke_in_bed(player, reason)` is announced after the place, the last act of the Hold. A blackout wake and the overnight never run at once: Scene Flow refuses the second request and this module asks again on `transition_finished`.
**ADR Version**: 2026-12-14 (ADR-0003); 2026-12-16 (ADR-0007)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: Global transforms read as identity outside the tree, so `wake_point()` is read only after the area is added (ADR-0007).

**Control Manifest Rules (this layer)**:
- Required: The owner places the player as its last act before `release(player)`, only inside Hold.
- Forbidden: Never place a player outside a transition's Hold.
- Guardrail: ≤ 0.05 ms per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/day-night-sleep.md`, scoped to this story:*

- [ ] **AC-15 (fakes):** with the player on the kayak at midnight, after the overnight the fake placer was called with the shack bed's wake point for that slot, the kayak's return to its dock was requested, and Gameplay input is live.
- [ ] **AC-15 (blackout):** a blackout `wake_in_bed(player, &"blackout")` runs a transition with a place and `woke_in_bed(player, &"blackout")`, runs none of rule 8's steps, and leaves `time_of_day` unchanged.
- [ ] A handover that falls due during a blackout wake is refused by Scene Flow and requested again on `transition_finished`, so the two never run at once; `woke_in_bed` is announced after the place in both cases.

---

## Implementation Notes

*Derived from ADR-0003 Decision 7, ADR-0007 points 6–9 and GDD rule 9:*

- Slot 1 (host, slot 0 at run time) wakes in the bed; the others at their own `bedside_point` (Player Controller rule 17); `AreaRoot.wake_point(player)` gives it.
- The place adds no fade of its own; the fade is Scene Flow's.
- Hunger, Munchies & Drunk calls `wake_in_bed(player, &"blackout")` (its rule 13); it is built later and holds this module from its `setup`.
- Use fakes for Scene Flow, the area and the placer until those epics land.

---

## Out of Scope

- Player Controller epic: `place` and the kayak's return
- Hunger, Munchies & Drunk epic: triggering the blackout

---

## Files

- src/day_night_sleep/day_night_sleep.gd
- tests/integration/day_night_sleep/day_night_sleep_wake_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/day_night_sleep/day_night_sleep_wake_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/day-night-sleep/story-007-overnight-handover.md`
- Unlocks: None
