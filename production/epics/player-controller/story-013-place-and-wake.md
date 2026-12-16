# Story 013: `place`, wake points and load placement

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (rule 17; Interactions with Other Systems)
**Requirement**: `TR-player-controller-004`, `TR-player-controller-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics (with ADR-0007 for placement in a Hold)
**ADR Decision Summary**: `place(player, point: Transform3D)` sets the active body to On foot at `point`, zeroes velocity, `head_yaw`, pitch, capsize and every paddle hold, parks the kayak at the slot's berth, resets interpolation and announces `player_state_changed`. It is the only placement. Earlier modules reach it only by registration (`register_wake_placer`); a `place` called by a transition owner cancels a running player fade. Each player slot has one wake point.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0007); the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Earlier modules reach Player Controller only through registrations; `place` and any teleport reset interpolation.
- Forbidden: Never call a module built later.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, scoped to this story:*

- [ ] **AC-23:** a capsized kayak at 3 m/s with two holds up and `head_yaw` 60° called with `place(bed)` leaves the player On foot at the bed's point and facing, speed 0, pitch 0, `head_yaw` 0, no hold, no capsize, with the kayak at its berth.
- [ ] **AC-24:** a player paddling at 23:59 wakes On foot in the shack bed after the overnight and the kayak is at the dock; the same holds when the clock reaches midnight during Boarding.
- [ ] **AC-25:** a Turn & Burn save made while paddling, loaded, leaves the player On foot at the saved area's shack point with the kayak at its berth.

---

## Implementation Notes

- Day, Night & Sleep's wake placer registration is built in `production/epics/day-night-sleep/story-008-wake-in-bed.md`; this story registers the real handler.
- A load places through Scene Flow's Hold (ADR-0007); Save/Load rule 7 owns that the saved area's shack point is used.
- One wake point per player slot (rule 17): slot 1's is the bed's point.

---

## Out of Scope

- Story 018: `lie_down` and `get_up`
- Main Menu & Intro: New Sesh's Start placement

---

## Files

- src/player_controller/player_controller.gd
- tests/integration/player_controller/player_controller_place_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/player_controller/player_controller_place_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-012-boarding-berth-and-disembarking.md`, `production/epics/day-night-sleep/story-008-wake-in-bed.md`, `production/epics/save-load/story-004-restore-upgrades-and-refusals.md`
- Unlocks: `story-017-stuck-placement-and-player-fade.md`, `story-018-in-bed.md`
