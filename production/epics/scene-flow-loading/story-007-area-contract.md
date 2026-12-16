# Story 007: Area contract and area check

> **Epic**: Scene Flow & Loading
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (rule 14: a refused area is a failed load); `design/gdd/player-controller.md` (rules 15–17, 22: the markers)
**Requirement**: `TR-scene-flow-loading-???` (no registry entry: the area contract's requirements come from Player Controller's and Shade's GDDs and ADR-0007 point 2; the wake point is `TR-player-controller-006`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions
**ADR Decision Summary**: Every area scene's root is an `AreaRoot` (`Node3D`) whose typed exports are the area's facts: `area_id`, `water_height_m`, `pond_north_deg`, `launch_point`, `disembark_point`, `berths` (4), `join_point`, `bed_point`, `lie_points` (4), `bedside_points` (4), `casters`. Queries: `wake_point(player)` (slot 0 the bed, others their `bedside_point`) and `berth(player)`. `AreaRoot.check(report)` runs at load and in CI: every export set, four of each slot-indexed marker, each `launch_point` more than `berth_radius_m × berth_exit_factor` from its berth, every `Interactable` id known to the data. `bind(services)` runs before `add_child` and registers `Interactable`s; `unbind()` removes them.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: Verified on 4.7.2: typed `@export` Node and `Array[Marker3D]` references are set right after `instantiate()`, before `add_child`, but global transforms read as identity (with an error) until the node is in the tree. So `wake_point()`, `berth()` and the distance check run only after `add_child`; `bind` reads only references and ids. An instance id taken before `add_child` equals a cast's `collider_id`.

**Control Manifest Rules (this layer)**:
- Required: Every area scene's root is an `AreaRoot` with typed exports; read area facts only through them and `wake_point()`/`berth()`. Every area scene passes `AreaRoot.check()` at load and in CI. A scene root Scene Flow instantiates has `bind(services)`, run before it enters the tree.
- Forbidden: Never find area facts by `find_child`, node name or group. Never let anything under `AreaSlot` reference anything under `Players`.
- Guardrail: area check once per load.

---

## Acceptance Criteria

*From ADR-0007 point 2 and its Validation Criteria, scoped to this story:*

- [ ] A test area with every export set passes `check()`; `wake_point(0)` is the bed and `wake_point(1..3)` the matching `bedside_points`; `berth(p)` is the slot's berth.
- [ ] An area missing a berth, one whose `launch_point` is 3.0 m from its berth (with the default `berth_radius_m × berth_exit_factor` above that), and one with an `Interactable` id unknown to the data each fail with a report naming the problem.
- [ ] `bind(services)` before `add_child` registers each `Interactable` with `services.interaction.add_interactable` and reads no transform; `unbind()` removes them.

---

## Implementation Notes

- `ShadeCaster` (a `Marker3D` with `height_m`, `crown_width_m`, `is_structure`) and `Interactable` (`StaticBody3D` with `id`, `owner_kind`) are declared here as the area's types; their behaviour belongs to Shade and Interaction.
- `berth_radius_m` and `berth_exit_factor` are Player Controller's knobs (ADR-0006); read them from its tuning data, not code.
- Tests use a fake `Interaction` with `add_interactable`/`remove_interactable`.
- The light profile and Interior region are added by ADR-0010 (Accepted 2026-12-16).

---

## Out of Scope

- Story 009: loading and binding the area at boot
- Interaction epic: what `add_interactable` does

---

## Files

- src/scene_flow/area_root.gd
- src/scene_flow/shade_caster.gd
- src/interaction/interactable.gd
- tests/unit/scene_flow/scene_flow_area_contract_test.gd
- tests/fixtures/areas/test_area.tscn

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/scene_flow/scene_flow_area_contract_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/session-composition/story-008-services-bundle-and-bind.md`
- Unlocks: `story-008-area-catalogue-and-section.md`, `story-009-boot-and-main-wiring.md` (in `production/epics/scene-flow-loading/`)
