# Story 009: Boot: build at step 8, load and bind the area, reveal

> **Epic**: Scene Flow & Loading
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (rules 1 and 6)
**Requirement**: `TR-scene-flow-loading-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions (with ADR-0002 for the build)
**ADR Decision Summary**: `Main` builds Scene Flow at step 8 with `setup(session, events, input, frame, save, day, areas, knobs)`; in it Scene Flow creates `AreaSlot` under `frame.get_world_viewport()` and the cover layer, hands `register_transitions(request, current_area)` to Save/Load and Day, Night & Sleep, and registers the `area` section. After step 12 `Main` calls `load_initial_area(area_id, services)`: load, instantiate, `bind(services)` before `add_child` under `AreaSlot`, then the area check and `area_ready(area_id)`. Then `Main` closes save registration, calls `new_game()`, places slot 0 at `current_area().wake_point(0)` and calls `reveal_boot()`, which fades up from an opaque cover and sets the Gameplay context. `Main._process` ticks Scene Flow with real `delta`.
**ADR Version**: 2026-12-16 (ADR-0007); 2026-12-14 (ADR-0002)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: A SubViewport with `own_world_3d` has a null `world_3d` property; use `find_world_3d()`. Still to check (ADR-0007 Verification item 2): the boot load time of the home area on the Mac, behind the opaque cover.

**Control Manifest Rules (this layer)**:
- Required: Build order step 8 is SceneFlow; `setup` before `add_child`. `bind` runs before the scene enters the tree. Earlier modules reach Scene Flow only through `register_transitions`. `Main` closes registration after the area is bound, then `new_game()`. `area_ready` carries only the id.
- Forbidden: Never use `SceneTree.change_scene_*`. Never read the SubViewport's `world_3d` property.
- Guardrail: area check once per load.

---

## Acceptance Criteria

*From ADR-0007 point 4 and its Validation Criteria, scoped to this story:*

- [ ] Boot builds Scene Flow at step 8, ticks it from `Main._process` with real `delta`, and hands `register_transitions` to Save/Load and Day, Night & Sleep (fakes where those modules aren't built).
- [ ] Boot loads the test area, binds it before `add_child` under `AreaSlot`, runs its check, announces `area_ready(area_id)`, closes save registration and runs `new_game()` in that order; a failing area check is a fatal boot error with the report.
- [ ] `Main` places slot 0 at `wake_point(0)` with no `woke_in_bed`, then `reveal_boot()` fades up from black and the context is Gameplay when it completes; the boot load time on the Mac is recorded (Verification item 2).

---

## Implementation Notes

- **No epic owns the greybox home-and-pond scene** that ADR-0007 blocks. This story boots the test area fixture from story 007; swap in the greybox scene when its owner (likely Player Controller or a level story) delivers it.
- Player Controller's `place` may not exist yet; use a fake placer and record the call.
- Fill `Services.interaction` only if Interaction is built; ADR-0007 lists `session`, `events`, `day`, `interaction` at MVP.

---

## Out of Scope

- Session & Composition story 009: the full MVP build order
- Vertical Slice: Start and Repack replace this boot path (stories 015 and 016)

---

## Files

- src/scene_flow/scene_flow.gd
- src/main/main.gd
- tests/integration/scene_flow/scene_flow_boot_test.gd
- production/qa/evidence/scene-flow-boot-load-time.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/scene_flow/scene_flow_boot_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-003-context-time-and-input.md`, `story-007-area-contract.md`, `story-008-area-catalogue-and-section.md` (in `production/epics/scene-flow-loading/`); `production/epics/day-night-sleep/story-012-main-wiring.md`; the Retro Rendering RetroFrame story (not yet written)
- Unlocks: `production/epics/scene-flow-loading/story-010-overnight-through-scene-flow.md`; `production/epics/session-composition/story-009-mvp-build-order-and-boot-tail.md`
