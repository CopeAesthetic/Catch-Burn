# Story 004: Movement only in Gameplay; frozen steps

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (rules 2, 8; Edge Cases "Input and contexts")
**Requirement**: `TR-player-controller-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics (with ADR-0002 for `game_dt`)
**ADR Decision Summary**: The physics tick runs on game time, driven by `Main`: Player Controller asks `Session.game_dt(delta, player)` per slot, and when it returns 0 (the solo `&"settings"` stop, a solo transition, the overnight) that slot's step is skipped entirely (no `move_and_slide`, no timers) and its previous pose is set equal to its current one. The engine is never paused.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6)
**Engine Notes**: `Main._physics_process` calls `physics_tick`; Player Controller does not implement `_physics_process`.

**Control Manifest Rules (this layer)**:
- Required: Skip a slot's physics step when `Session.game_dt(delta, player)` is 0 and set previous pose equal to current pose.
- Forbidden: Never implement `_physics_process` in a module; never pause the tree.
- Guardrail: ≤ 0.2 ms per physics step for four controllers.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, scoped to this story:*

- [ ] **AC-4:** a player on foot on the dock, with every Gameplay action of Settings & Input rule 1 pressed and held in turn, never changes the body's height and never leaves On foot, except Boarding by `interact` while facing the kayak.
- [ ] **AC-5:** a player walking at 2.5 m/s when the phone opens stops within 0.27 m and the camera does not move while the mouse moves; closing the phone with W still held resumes walking from that frame.
- [ ] With `game_dt` 0 (the solo pause, a solo transition) the slot's step is skipped, its previous pose equals its current pose, and on resume the speed and position continue from where they stopped.

---

## Implementation Notes

- Outside Gameplay `move` and `look` read zero: an on-foot body eases to a stop (Formula 1) and a coasting kayak slows under its own drag. Nothing is queued; a held key counts from the return.
- The first `look` frame after a context return is discarded (Edge Cases); story 005 owns that rule's test.
- Use a fake `Session` returning 0 or `delta` for `game_dt`.

---

## Out of Scope

- Story 005: look discard after context return
- Kayak coasting (story 009)

---

## Files

- src/player_controller/player_controller.gd
- tests/integration/player_controller/player_controller_contexts_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/player_controller/player_controller_contexts_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-003-walk-velocity.md`, `production/epics/session-composition/story-003-game-time-and-time-stops.md`, `production/epics/settings-input/story-006-seven-contexts.md`
- Unlocks: `story-009-kayak-speed-and-drag.md`
