# Story 016: Home scene walkable safety and on-foot pass-through

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (rule 9; AC-31; Edge Cases "On foot")
**Requirement**: `TR-player-controller-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics
**ADR Decision Summary**: The collision of every step on a walkable route is a ramp no steeper than `floor_max_angle_deg` (40°); the visible steps are unchanged and `step_height_m` (0.3 m) is an authoring rule checked by a scene check. There is no step-up code. Foot bodies are on layer `foot_body` with no mask for each other, so bodies on foot pass through each other; kayaks do collide.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6; the capsule on a 40° ramp and corners is proved in story 001)
**Engine Notes**: AC-31 needs a scene-check script; the GDD notes `/test-setup` or the first Godot story must provide it.

**Control Manifest Rules (this layer)**:
- Required: Every step on a walkable route has ramp collision no steeper than `floor_max_angle_deg`, checked by the scene check.
- Forbidden: Never write step-up code.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, scoped to this story:*

- [ ] **AC-31:** a scripted walker holding `move` into every edge of the shack, porch, path and dock for 10 s each never enters the water or leaves the walkable area; every walkable route has no step over 0.3 m and no slope over 40°; every `launch_point` is more than `berth_radius_m × berth_exit_factor` (3.75 m) from its berth marker.
- [ ] **AC-33:** two players on foot in co-op (two local slots) who walk into each other in the shack doorway pass through each other.

---

## Implementation Notes

- The scene-check script is reusable by Scene Flow and level work: place it under `tools/` and call it from the test.
- The walker is not placed at the shack door during the 10 s hold (AC-32's stuck test is story 017).
- The home scene is the one built under Scene Flow's area contract.

---

## Out of Scope

- Story 017: the stuck placement
- Multiplayer: replicated two-player state

---

## Files

- tools/scene_check/walkable_scene_check.gd
- tests/integration/player_controller/player_controller_home_scene_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/player_controller/player_controller_home_scene_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-003-walk-velocity.md`, `story-012-boarding-berth-and-disembarking.md`, `production/epics/scene-flow-loading/story-007-area-contract.md`
- Unlocks: None
