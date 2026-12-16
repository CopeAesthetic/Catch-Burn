# Story 015: Start (New Sesh)

> **Epic**: Scene Flow & Loading
> **Status**: Blocked — BLOCKED: ADR-0013 (loading) and ADR-0012 (save files) are not written. Start loads the home level behind the intro and writes the first save to a slot. Write and accept both ADRs, then add them to this story's ADR fields.
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (rules 4, 10, 12 and 13)
**Requirement**: `TR-scene-flow-loading-002`, `TR-scene-flow-loading-006` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0013 and ADR-0012 (not written), with ADR-0007 for the contract
**ADR Decision Summary**: ADR-0007: Main Menu & Intro's Start replaces the MVP boot path at the Vertical Slice; its owner places in Hold. Start's Cover is a fade from the menu, the intro, then a fade; the first save is the last act of Hold, after `place`.
**ADR Version**: 2026-12-16 (ADR-0007); ADR-0012, ADR-0013 unversioned (not written)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (loading NOT SOURCEABLE)
**Engine Notes**: None until ADR-0013.

**Control Manifest Rules (this layer)**:
- Required: The owner places as its last act before `release`, inside Hold (Start's first save is the one act after it).
- Forbidden: Scene Flow never writes a save.
- Guardrail: none until ADR-0013.

---

## Acceptance Criteria

*From GDD `design/gdd/scene-flow-loading.md`, scoped to this story:*

- [ ] **AC-9:** a New Sesh into an empty slot writes the first save once, after `place` and before Reveal; a quit before the first save begins writing exits at once with the replaced slot byte for byte unchanged; a quit during the write lets it finish, then exits.
- [ ] **AC-29:** a 20 s intro with a 3 s load shows no loading card; a 2 s intro with a 7 s load shows the card after the intro's fade until the load is done, with no minimum; `hold_cap_s` counts from the start of Hold.
- [ ] **AC-31:** a home level that fails 5 s into a 20 s intro lets the intro and fade finish, then Hold goes to Failed in its first frame and the menu shows "Couldn't load [area]. Your save is untouched."; nothing was written.
- [ ] **AC-33:** a failed first save (read-only folder) leaves the replaced slot unchanged, releases Hold, and shows "Couldn't save" once after the fade up.

---

## Implementation Notes

- AC-40's third part (Start's fade from the menu begins on the request frame; the intro's first frame follows alpha 1) goes here too once unblocked.

---

## Out of Scope

- Main Menu & Intro epic: the intro and the menu
- Save/Load epic: the slot and the write

---

## Files

- tests/integration/scene_flow/scene_flow_start_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/scene_flow/scene_flow_start_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: ADR-0012, ADR-0013 (not written); `production/epics/scene-flow-loading/story-014-load-events-and-failed.md`; Main Menu & Intro and Save/Load epics
- Unlocks: None
