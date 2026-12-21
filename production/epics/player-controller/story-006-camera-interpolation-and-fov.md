# Story 006: Camera, interpolation above 60 Hz and field of view

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Visual/Feel
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (rules 4, 6 camera; AC-9, AC-36; Game Feel)
**Requirement**: `TR-player-controller-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics (with ADR-0001 for the camera)
**ADR Decision Summary**: `physics/common/physics_interpolation` stays off and `physics_jitter_fix` keeps its default 0.5. Each body keeps its previous and current pose, saved at the start of every physics step; each rendered frame `tick(delta)` reads `Engine.get_physics_interpolation_fraction()` and places the local player's one `Camera3D` (`top_level`, under the world viewport) at the blended position plus eye height with the current look angles. `place` and a frozen step set previous = current. Field of view is vertical and applied on the frame the setting changes.
**ADR Version**: 2026-12-16 (ADR-0006)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (3D physics interpolation moved to `SceneTree` in 4.5; behaviour NOT SOURCEABLE locally)
**Engine Notes**: ADR-0006 Verification still to prove: AC-36 on the 120 Hz Mac. Verified already: the interpolation fraction works with the engine's interpolation off and alternates evenly at jitter fix 0.5; physics steps run before `_process`.

**Control Manifest Rules (this layer)**:
- Required: Smooth by our own interpolation; use current (unblended) look angles for rotation; `place` and any teleport reset interpolation.
- Forbidden: Never turn on `physics/common/physics_interpolation`.
- Guardrail: per-frame cost is two pose blends and a camera transform.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, scoped to this story:*

- [ ] **AC-36:** at 144 Hz, holding `move.x` −1 in the kayak for 1 s with camera yaw sampled every rendered frame gives at least 140 distinct values with steps of 0.625° (±5%), not 60 repeated pairs; walking at 2.5 m/s changes the camera position on every rendered frame.
- [ ] **AC-9:** with the Field of view setting at 90°, retained screenshots at 16:9 and 21:9 show the same object at the same distance spanning the same number of internal lines, and the camera reports a vertical field of view of 90°; changing the setting with Settings open applies on the next rendered frame.

---

## Implementation Notes

- Evidence: retained screenshots and the 144 Hz sample log in `production/qa/evidence/player-controller-camera-evidence.md`, with lead sign-off (Visual/Feel).
- The camera is one per machine, created by Player Controller; ADR-0001 owns what renders through it.
- Walking and paddling must exist to sample; the AC-36 test may use a scripted `move.x` and a fixed render step count.

---

## Out of Scope

- Story 007: sway and `aim_ray`
- Story 008: the hull visual

---

## Files

- src/player_controller/player_camera.gd
- src/player_controller/player_controller.gd
- tests/unit/player_controller/player_controller_camera_test.gd
- production/qa/evidence/player-controller-camera-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: retained screenshots + lead sign-off in `production/qa/evidence/player-controller-camera-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-005-look-angles-and-eye-height.md`, `production/epics/retro-rendering/EPIC.md` (the frame the camera renders through; no story file yet)
- Unlocks: `story-007-sway-and-aim-ray.md`, `story-008-hull-and-bow-visual.md`
