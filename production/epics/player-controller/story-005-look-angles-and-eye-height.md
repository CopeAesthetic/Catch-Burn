# Story 005: Look angles, eye height and focus loss

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (rules 3, 5; Formula 2; Edge Cases)
**Requirement**: `TR-player-controller-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics
**ADR Decision Summary**: `look` is applied in `tick(delta)` every rendered frame (mouse and stick), never waiting for a physics step. The camera's rotation uses the current look angles, never blended; on foot the body yaw and pitch come from `look`.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6; interpolation behaviour NOT SOURCEABLE locally, but not used here)
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Apply `look` every rendered frame in `tick`; the camera never rolls except for sway.
- Forbidden: Never read `look` through an edge.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, scoped to this story:*

- [ ] **AC-6:** on foot at pitch 0, a look input of 100° down gives pitch −80°; the next frame asking 5° up gives −75° at once (the excess was discarded); in the kayak the clamps are −40° and +30°.
- [ ] **AC-8:** with defaults on level floor the camera is 1.60 m (±0.01) above the floor; in the kayak at rest with `sway_scale` 0 it is 1.15 m (±0.01) above the water.
- [ ] **AC-11:** with the window unfocused and the mouse moved 2,000 counts, the view has not changed when focus returns and Gameplay resumes; the first `look` frame after any context return is discarded.

---

## Implementation Notes

- Formula 2 is a pure function `apply_look(angles, look_delta, limits)`; the clamp discards the excess so reversing responds at once.
- Camera creation (one per machine, `top_level`) is story 006; this story writes the angles and the eye-height placement into the slot's state and reads them in tests.

---

## Out of Scope

- Story 006: the camera node, interpolation and field of view
- Story 010: kayak `head_yaw`

---

## Files

- src/player_controller/look_angles.gd
- src/player_controller/player_controller.gd
- tests/unit/player_controller/player_controller_look_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/player_controller/player_controller_look_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-003-walk-velocity.md`, `production/epics/settings-input/story-004-look-formulas.md`
- Unlocks: `story-006-camera-interpolation-and-fov.md`, `story-010-kayak-heading-head-yaw-and-holds.md`
