# Story 017: Back to the menu

> **Epic**: Scene Flow & Loading
> **Status**: Blocked — BLOCKED: ADR-0013 (loading) is not written. Back to the menu loads the menu scene before freeing the area. Write and accept ADR-0013, then add it to this story's ADR fields.
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (rules 3, 4, 9 and 14)
**Requirement**: `TR-scene-flow-loading-002`, `TR-scene-flow-loading-006` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0013 (not written), with ADR-0007 for the contract
**ADR Decision Summary**: ADR-0007: Save/Load requests back to the menu through `register_transitions` (Turn & Burn). For this kind Scene Flow is the owner: it loads the menu scene and releases once it has loaded, then frees the area. It is a load kind with no loading screen and no minimum, and announces no load events.
**ADR Version**: 2026-12-16 (ADR-0007); ADR-0013 unversioned (not written)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (loading NOT SOURCEABLE)
**Engine Notes**: `unbind()` runs before the area is freed.

**Control Manifest Rules (this layer)**:
- Required: `unbind` runs before an area is freed. Earlier modules reach Scene Flow only through `register_transitions`.
- Forbidden: Never use `SceneTree.change_scene_*`.
- Guardrail: none until ADR-0013.

---

## Acceptance Criteria

*From GDD `design/gdd/scene-flow-loading.md`, scoped to this story:*

- [ ] **AC-10:** after Turn & Burn's save, the screen fades to black, the area is freed, the main menu shows at its pinned Dusk light, and the context is Main Menu once the fade up completes.
- [ ] **AC-30:** a menu scene that fails to load, or hasn't loaded at 60 s, ends Failed with the area not freed, revealed with "Couldn't reach the main menu. Your game is saved.", the context Gameplay, and `transition_finished(player, kind, false)` once; the message posts on the first Gameplay frame.
- [ ] **AC-32:** a quit during this transition's Hold exits at once with no second save; a quit during a failed Repack's fade up, or during a Repack's loading screen, also exits at once with nothing written.

---

## Implementation Notes

- AC-32's Repack cases need story 016's fakes; split them out at readiness if story 016 is not done first.

---

## Out of Scope

- Save/Load epic: Turn & Burn and the quit queue
- Main Menu & Intro epic: the menu scene

---

## Files

- src/scene_flow/scene_flow.gd
- tests/integration/scene_flow/scene_flow_back_to_menu_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/scene_flow/scene_flow_back_to_menu_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: ADR-0013 (not written); `production/epics/scene-flow-loading/story-014-load-events-and-failed.md`; Save/Load and Main Menu & Intro epics
- Unlocks: None
