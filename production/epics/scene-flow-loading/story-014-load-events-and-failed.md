# Story 014: Load events and the Failed outcome

> **Epic**: Scene Flow & Loading
> **Status**: Blocked — BLOCKED: ADR-0013 (Vertical Slice area swap and loading) is not written. How a scene loads in the background, and whether two scenes can coexist, are NOT SOURCEABLE from the engine reference (GDD Open Question 2). Add a core/loading engine reference, run `/architecture-decision` for ADR-0013, accept it, then add it to this story's ADR fields.
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (rules 13 and 14)
**Requirement**: `TR-scene-flow-loading-006` (provisional ID), `TR-scene-flow-loading-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0013 (not written), with ADR-0007 for the contract
**ADR Decision Summary**: ADR-0007 fixes the contract: a load kind (Start, Repack, Travel, back to the menu) whose Hold passes `hold_cap_s` or whose owner reports a failure goes to Failed; a failure reported during Cover is held until Hold's first frame. The load mechanism and `load_started`/`load_finished` timing are ADR-0013's.
**ADR Version**: 2026-12-16 (ADR-0007); ADR-0013 unversioned (not written)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (loading NOT SOURCEABLE)
**Engine Notes**: Background loading and two live areas are out of ADR-0007's scope (ADR-0013).

**Control Manifest Rules (this layer)**:
- Required: Scene Flow never writes a save or decides an owner's work is done. The hold watchdog uses `Time.get_ticks_msec()`.
- Forbidden: Never place a player outside a transition's Hold.
- Guardrail: none until ADR-0013 sets one (GDD Open Question 11: post-load frame cost).

---

## Acceptance Criteria

*From GDD `design/gdd/scene-flow-loading.md`, scoped to this story:*

- [ ] **AC-19:** a Repack whose owner reports a failed load 1.0 s into Hold ends Failed: the menu is revealed with "Couldn't load [area]. Your save is untouched.", the save is unchanged and the context is Main Menu; on Start, no first save was written.
- [ ] **AC-20 (load part):** a load whose owner hasn't released at 60 s fails at 60 s.
- [ ] **AC-36:** a Repack or Travel naming an entry point the destination doesn't have makes the owner report a failure; rule 14 applies and `place` was never called.
- [ ] **AC-39:** with a fake loader, `load_started` is announced on acceptance for Start and Travel and on Hold's first frame for Repack, `load_finished(kind, ok)` follows when the loader reports, and back to the menu announces neither.

---

## Implementation Notes

- AC-38 (a Travel that fails behind its cutscene) and AC-14 (a skipped Travel waits for its load) go with the Pond & Area Travel epic, which isn't designed.

---

## Out of Scope

- Stories 015–017: the kinds themselves
- Pond & Area Travel (not designed): AC-14, AC-23, AC-38

---

## Files

- src/scene_flow/scene_flow.gd
- tests/unit/scene_flow/scene_flow_load_failure_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/scene_flow/scene_flow_load_failure_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: ADR-0013 (not written); `production/epics/scene-flow-loading/story-005-hold-watchdog.md`
- Unlocks: `story-015-start-new-sesh.md`, `story-016-repack-and-loading-card.md`, `story-017-back-to-the-menu.md` (in `production/epics/scene-flow-loading/`)
