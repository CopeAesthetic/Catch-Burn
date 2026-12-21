# Story 007: Main wiring: step 5, the rng section, close and new_game

> **Epic**: Save/Load (Repack)
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/save-load.md` (rule 9)
**Requirement**: `TR-save-load-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership (with ADR-0002 for the build and `rng`, ADR-0007 for the close and `register_transitions`)
**ADR Decision Summary**: `Main` constructs `SaveRegistry` at step 5 and passes it to every module that registers a section. `Main` registers Session's `rng` world section (512 B) from `rng_section()`/`restore_rng()`. Scene Flow hands it `register_transitions(request, current_area)` in its own `setup` (ADR-0007). After the area is bound, `Main` calls `close_registration()`, then `new_game()`.
**ADR Version**: 2026-12-16 (ADR-0008, ADR-0007); 2026-12-14 (ADR-0002)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Build order step 5 is SaveRegistry. `Main` closes registration after the area is bound, then `new_game()`.
- Forbidden: Never call a module built later.
- Guardrail: `rng` section ≤ 512 bytes.

---

## Acceptance Criteria

*From ADR-0008 Decisions 1 and 8, ADR-0002 and ADR-0007 point 4, scoped to this story:*

- [ ] `Main` builds `SaveRegistry` at step 5, passes it to the modules that register sections, and registers the `rng` section; its worst-case fixture is ≤ 512 bytes.
- [ ] `register_transitions(request, current_area)` stores both Callables as given, and a test with a stub Scene Flow sees them stored after the build.
- [ ] After the area is bound, boot calls `close_registration()` then `new_game()` once; a section registered after the close fails the build.

---

## Implementation Notes

- The `rng` section's content and round trip are Session & Composition story 002; this story only registers it.
- Nothing calls the stored transition Callables until the Vertical Slice (back to the menu and Repack, stories 009–010).

---

## Out of Scope

- Session & Composition story 002: the `rng` section itself
- Scene Flow story 009: the boot tail that calls close and `new_game`

---

## Files

- src/main/main.gd
- src/save/save_registry.gd
- tests/integration/save_registry/save_registry_main_wiring_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/save_registry/save_registry_main_wiring_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/save-load/story-003-new-game-snapshot-and-slots.md`; `production/epics/session-composition/story-002-session-rng-save-section.md`, `story-005-main-composition-root.md`
- Unlocks: `production/epics/day-night-sleep/story-009-day-save-section.md`, `production/epics/scene-flow-loading/story-008-area-catalogue-and-section.md`, `production/epics/scene-flow-loading/story-009-boot-and-main-wiring.md`
