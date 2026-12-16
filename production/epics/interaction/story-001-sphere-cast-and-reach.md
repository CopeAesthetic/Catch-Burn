# Story 001: Sphere cast and reach (Formula 1)

> **Epic**: Interaction (E)
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/interaction.md` (rules 1, 3; Formula 1)
**Requirement**: `TR-interaction-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics
**ADR Decision Summary**: Interaction's `physics_tick` runs once per local player per physics step, after Player Controller's, in Gameplay only, on the world viewport's direct space state with the cast mask of the layer table and the player's own bodies excluded by RID. First `get_rest_info()` with the sphere at `aim_origin` (a sweep misses anything already overlapped), then `cast_motion()` of a `SphereShape3D` of `target_radius_m` along `aim_direction` for `L`; `[1, 1]` is no hit; at the unsafe fraction `get_rest_info()` gives the contact and `instance_from_id(info.collider_id)` the collider. One cast per local player per step; no `RayCast3D` or `ShapeCast3D` nodes.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6; `cast_motion` and `get_rest_info` verified on 4.7.2)
**Engine Notes**: A body added in a step is seen by casts from the next step, so tests step once after building a scene. The direct space state is used only inside `physics_tick`.

**Control Manifest Rules (this layer)**:
- Required: One sphere cast per local player per step: `get_rest_info()` at the origin first, then `cast_motion()`; use the direct space state only inside `physics_tick`.
- Forbidden: Never use `RayCast3D` or `ShapeCast3D` nodes for Interaction; never set `collide_with_areas`; never use bare numbers for layers or masks.
- Guardrail: ≤ 0.1 ms per local player per step (story 009).

---

## Acceptance Criteria

*From GDD `design/gdd/interaction.md`, scoped to this story:*

- [ ] **AC-1:** with two interactables on the view line, one 1.2 m and one 1.7 m ahead, the target is the one at 1.2 m and exactly one prompt model exists; when the nearer is removed the target is the one at 1.7 m on the next step.
- [ ] **AC-2:** with `reach_m` 2.0 and `target_radius_m` 0.12, a flat-faced interactable facing the player is the target at 1.9 m and at 1.99 m, and not at 2.1 m (not held).
- [ ] **AC-3:** at 1.5 m an interactable whose edge is 0.10 m off the view centre line is the target and at 0.15 m off is not; with `target_radius_m` 0 the 0.10 m case is not.

---

## Implementation Notes

- `Interaction.physics_tick(delta)` casts for each local player; the cast mask is `solid | cast_blocking | interactable | foot_body | kayak` through the constants of Player Controller story 001.
- The limit is tested just inside it, not on it (AC-2).
- Interactables' use colliders are `StaticBody3D`s; the cast returns the body Interaction looks up by instance id.

---

## Out of Scope

- Story 002: held target reach, walls and ties
- Story 003: registration of interactables

---

## Files

- src/interaction/interaction.gd
- src/interaction/target_cast.gd
- tests/unit/interaction/interaction_target_cast_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/interaction/interaction_target_cast_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-001-bodies-layers-and-physics-budget.md`, `production/epics/player-controller/story-007-sway-and-aim-ray.md`
- Unlocks: `story-002-held-reach-walls-and-ties.md`, `story-003-interactable-registration-and-data.md`
