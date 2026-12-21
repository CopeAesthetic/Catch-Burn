# Story 019: Published state and footstep events

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (States and Transitions; Visual/Audio Requirements)
**Requirement**: `TR-player-controller-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `state(player)` returns the player's mode and `player_state_changed(player, old, new)` is announced through the Event Hub on each change; events carry slot ids and content ids, never nodes. Audio events are announced on the Hub too.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Every per-player event carries the slot.
- Forbidden: Never pass a `Node` or live module object in a signal.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, ADR-0003 and Requirement TR-003, scoped to this story:*

- [ ] **AC-38:** a player walking 7 m on the dock at 2.5 m/s fires `footstep` 10 times (±1), each carrying the dock-wood surface.
- [ ] `state(player)` reports one of On foot, Kayak, Boarding, Disembarking, Capsized, In Bed, and each change from stories 012, 013, 014 and 018 announces `player_state_changed` once with the old and new mode and the slot.
- [ ] A frozen step (`game_dt` 0) fires no `footstep` and no state change.

---

## Implementation Notes

- Footstep spacing is distance-based from the walked metres (a stride length knob), not time-based, so it respects the time stop.
- The surface comes from the floor collider's tag; the dock-wood tag is the only one at MVP.

---

## Out of Scope

- Audio epic: playing the sounds

---

## Files

- src/player_controller/player_controller.gd
- src/player_controller/footsteps.gd
- tests/unit/player_controller/player_controller_state_events_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/player_controller/player_controller_state_events_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-003-walk-velocity.md`, `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`
- Unlocks: None
