# Story 020: Main wiring at step 10 and the tick drivers

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (Interactions with Other Systems)
**Requirement**: `TR-player-controller-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics (with ADR-0002, ADR-0003 for composition)
**ADR Decision Summary**: Player Controller is built at step 10, after Day, Night & Sleep (6), Retro Frame (7) and Scene Flow (8), and before Interaction, Inventory and the Feature modules. `Main._physics_process` calls `physics_tick(delta)` in build order (Player Controller, then Interaction) and `Main._process` calls `tick(delta)`. `Main` calls `setup(...)` with exactly the references it needs, then registers the wake placer, the bed handlers and Scene Flow's transition-owner callbacks.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Physics steps run before `_process` in a frame (verified on 4.7.2).

**Control Manifest Rules (this layer)**:
- Required: `Main` is the only code that constructs a module or calls `setup`; build order = setup order = tick order.
- Forbidden: Never implement `_physics_process` or `_process` in the module itself.
- Guardrail: ≤ 0.2 ms per physics step for four controllers.

---

## Acceptance Criteria

*From ADR-0006 Decision 2 and 7, scoped to this story:*

- [ ] `Main.build()` constructs Player Controller at step 10 after Scene Flow with the knobs of story 002, registers the wake placer, `register_bed_handlers` and the transition-owner callbacks, and adds its node (the camera) to the tree.
- [ ] One physics step through `Main._physics_process` runs Player Controller before Interaction; one frame through `Main._process` calls `tick(delta)` after the physics step of that frame.
- [ ] `Main.shutdown()` calls Player Controller's `teardown()` in reverse build order and frees its bodies once, leaving no orphan nodes.

---

## Implementation Notes

- Until Interaction exists, a fake second physics module proves the order.
- `set_kayak` registration with Inventory is Inventory's call into this module (its epic).

---

## Out of Scope

- Session & Composition story 009: the full MVP order

---

## Files

- src/main/main.gd
- src/player_controller/player_controller.gd
- tests/integration/player_controller/player_controller_main_wiring_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/player_controller/player_controller_main_wiring_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-002-tuning-file-and-knob-schema.md`, `story-013-place-and-wake.md`, `production/epics/session-composition/story-006-main-tick-drivers.md`
- Unlocks: `production/epics/session-composition/story-009-mvp-build-order-and-boot-tail.md`
