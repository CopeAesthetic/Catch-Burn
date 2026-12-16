# Story 016: Repack and the loading card

> **Epic**: Scene Flow & Loading
> **Status**: Blocked — BLOCKED: ADR-0013 (loading) and ADR-0012 (save files) are not written. Repack reads the saved area from a slot and loads it behind the loading card. Write and accept both ADRs, then add them to this story's ADR fields.
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (rules 4, 10 and 14; Edge Cases on Damaged slots)
**Requirement**: `TR-scene-flow-loading-002`, `TR-scene-flow-loading-006` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0013 and ADR-0012 (not written), with ADR-0007 for the contract
**ADR Decision Summary**: ADR-0007: Save/Load reaches Scene Flow through `register_transitions` for Repack; Repack must read the saved area before it loads it (an ADR-0012 and ADR-0013 input). The loading card (area name and picture) is drawn on the cover layer at the Vertical Slice, for at least `load_min_s`.
**ADR Version**: 2026-12-16 (ADR-0007); ADR-0012, ADR-0013 unversioned (not written)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (loading NOT SOURCEABLE)
**Engine Notes**: None until ADR-0013.

**Control Manifest Rules (this layer)**:
- Required: Earlier modules reach Scene Flow only through `register_transitions`. The owner places as its last act before `release`.
- Forbidden: Scene Flow never writes a save.
- Guardrail: none until ADR-0013.

---

## Acceptance Criteria

*From GDD `design/gdd/scene-flow-loading.md`, scoped to this story:*

- [ ] **AC-8:** a Repack of a save in area X shows X's loading card for at least 1.5 s, announces `load_started` then `load_finished(ok)`, places each player at their wake point in X, hides the HUD, and writes no file in the slot before returning to Idle.
- [ ] **AC-25 (UI):** the card shows the destination's name and picture for at least 1.5 s (screenshot retained); with the picture missing, the name shows on black with the same minimum and the load does not fail.
- [ ] **AC-35:** a Damaged slot with no good backup shows Save/Load's notice instead of the load message; with a good backup the Repack completes, "Loaded the backup from Day N" posts on the first Gameplay frame, and the backup is copied over only at `transition_finished`.

---

## Implementation Notes

- AC-2 and AC-16's Repack totals (3.2 s with a 2.4 s load, 2.3 s with 0.3 s) and AC-18's `load_min_s` 5.0 check go here once unblocked.
- AC-27 (the area's light profile applied in Hold) waits on ADR-0010.

---

## Out of Scope

- Save/Load epic: reading the slot, the backup promotion
- ADR-0010 / Retro Rendering: AC-27

---

## Files

- src/scene_flow/loading_card.gd
- tests/integration/scene_flow/scene_flow_repack_test.gd
- production/qa/evidence/scene-flow-loading-card/

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/scene_flow/scene_flow_repack_test.gd` OR playtest doc; AC-25's screenshot in `production/qa/evidence/scene-flow-loading-card/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: ADR-0012, ADR-0013 (not written); `production/epics/scene-flow-loading/story-014-load-events-and-failed.md`; Save/Load and Main Menu & Intro epics
- Unlocks: None
