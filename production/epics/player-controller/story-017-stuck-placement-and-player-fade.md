# Story 017: Stuck placement and the player fade

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (Edge Cases "If the body is wedged"; Reference values `stuck_timeout_s`, `placeholder_fade_s`)
**Requirement**: `TR-player-controller-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics
**ADR Decision Summary**: The stuck placement, `lie_down` and `get_up` keep this system's `placeholder_fade_s` fade: one `CanvasLayer` at `UILayers.PLAYER_FADE` (below Scene Flow's cover, above the HUD and the phone) holding a full-screen black `ColorRect` with `MOUSE_FILTER_IGNORE`, drawn for the local player only. The fade runs on the slot's `game_dt` (half to black, the placement on the black frame, half back), so the solo pause freezes it; `move` is ignored while it runs. A `place` called by a transition owner cancels a running fade.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6)
**Engine Notes**: ADR-0011 sets the `UILayers.PLAYER_FADE` number; until it is Accepted use a named constant with a placeholder value that sits between the HUD and Scene Flow's 100.

**Control Manifest Rules (this layer)**:
- Required: The fade covers only `lie_down`, `get_up` and the stuck placement, timed on the slot's `game_dt`.
- Forbidden: Never add a real-time timer to the fade.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, scoped to this story:*

- [ ] **AC-32:** a test collider that leaves the body overlapping solid geometry it cannot leave, held for 2.0 s, places the player at the shack door's point through the 0.5 s fade; a player on foot against a rail or wall with one direction free, `move` held into it for 10 s, gets no placement and the body has not moved; a wedged test that fails on any frame before 2.0 s restarts the timer.
- [ ] The fade layer sits above the HUD and below Scene Flow's cover, ignores the mouse, freezes while `game_dt` is 0, and a `place` called by a transition owner sets its alpha to 0.

---

## Implementation Notes

- Wedged means the capsule overlaps geometry it cannot depenetrate from, or all four horizontal directions relative to the body are blocked at once; one free direction is not wedged.
- The layer constant comes from a hand-written `UILayers` script; confirm against ADR-0011 when it is accepted.

---

## Out of Scope

- Story 018: using the fade for `lie_down` and `get_up`

---

## Files

- src/player_controller/player_fade.gd
- src/player_controller/stuck_detector.gd
- tests/integration/player_controller/player_controller_stuck_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/player_controller/player_controller_stuck_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-013-place-and-wake.md`, `story-016-home-scene-walkable-safety.md`
- Unlocks: `story-018-in-bed.md`
