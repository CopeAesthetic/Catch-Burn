# Story 001: Bodies, collision layers and the physics budget

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (AC-34; Reference values)
**Requirement**: `TR-player-controller-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics
**ADR Decision Summary**: Each player slot has a foot body (`CharacterBody3D`, grounded, capsule r 0.3 m, h 1.7 m) and a kayak body (`CharacterBody3D`, floating, vertical cylinder of `kayak_radius_m`, `y` fixed to the water height), both created once and never freed while the slot exists; exactly one is active. Collision layers are named in `project.godot` (`solid`, `cast_blocking`, `interactable`, `foot_body`, `kayak`) and used through one constants script, never as literals. No `RigidBody3D`.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6; collision margins may differ from GodotPhysics3D)
**Engine Notes**: ADR-0006 Verification Required, still to prove here: a grounded capsule on a 40° ramp and at corners, and the kayak's `CylinderShape3D` under Jolt (the local reference says nothing about Jolt cylinders). Record each result in the test file.

**Control Manifest Rules (this layer)**:
- Required: Foot body `MOTION_MODE_GROUNDED`, kayak body `MOTION_MODE_FLOATING` with `wall_min_slide_angle = 0`; layers named in `project.godot` and referenced through one constants script a test compares with `ProjectSettings`.
- Forbidden: Never use a `RigidBody3D` for a player or kayak. Never use bare numbers for collision layers or masks.
- Guardrail: ≤ 0.2 ms per physics step for four controllers on the host, on min-spec hardware.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md` and ADR-0006, scoped to this story:*

- [ ] **AC-34:** four players' controllers running on the host, profiled on min-spec hardware for 60 s of paddling, average under 0.2 ms per physics step (the starting budget, confirmed in the first Godot profile; the measured number is recorded in the test).
- [ ] The layer constants script matches `ProjectSettings` `layer_names/3d_physics` (1 `solid`, 2 `cast_blocking`, 3 `interactable`, 4 `foot_body`, 5 `kayak`), and exactly one of a slot's two bodies has a non-empty collision layer and mask (the berthed kayak keeps layer `kayak`).
- [ ] A grounded foot capsule climbs a 40° ramp and rests in a corner without sinking or jittering, and the kayak cylinder slides along a wall under Jolt (ADR-0006 Verification (1), recorded).

---

## Implementation Notes

- This story builds the skeleton the later stories fill: `PlayerController` with `setup`, per-slot `PlayerSlot` state, `physics_tick(delta)` over four slots, and the two bodies per slot. The AC-34 test stays as the performance regression test for every later story.
- Collision layer names live in `project.godot`; the constants script is hand-written.
- A test scene is built under a `world` viewport node; step once after adding a body before querying it.

---

## Out of Scope

- Story 002: the tuning file and knob schema
- Stories 003 onward: the movement formulas

---

## Files

- src/player_controller/player_controller.gd
- src/player_controller/player_slot.gd
- src/player_controller/collision_layers.gd
- project.godot
- tests/unit/player_controller/player_controller_bodies_test.gd
- tests/unit/player_controller/player_controller_budget_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/player_controller/player_controller_bodies_test.gd` and `tests/unit/player_controller/player_controller_budget_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/session-composition/story-001-session-players-and-stream-seeds.md`
- Unlocks: `story-002-tuning-file-and-knob-schema.md` and every later story in `production/epics/player-controller/`
