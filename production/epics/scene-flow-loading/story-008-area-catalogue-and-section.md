# Story 008: Area catalogue and the area save section

> **Epic**: Scene Flow & Loading
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (rule 1: `target` is a scene id from data)
**Requirement**: `TR-scene-flow-loading-???` (no registry entry: ADR-0007 points 3–4 and ADR-0008 point 8)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions (with ADR-0008 for the section, ADR-0004 for the data)
**ADR Decision Summary**: `res://data/areas.json` maps each area id to a `uid://` scene path and display name, read in the data pass (policy `refuse`) into an `AreaCatalogue`. Transitions name areas by id, never by path. Scene Flow registers one world section, `area` (`{"area_id": String}`, 256 B): `new_game` sets the boot area, `to_plain` returns the current area's id; at MVP a `from_plain` naming another area logs it and keeps the loaded one.
**ADR Version**: 2026-12-16 (ADR-0007, ADR-0008); 2026-12-14 (ADR-0004)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: Still to check (ADR-0007 Verification item 3): `ResourceLoader.load("uid://…")` for area paths, and that the export filter includes scenes named only in JSON.

**Control Manifest Rules (this layer)**:
- Required: `res://data/areas.json` maps area ids to `uid://` scene paths. A module registers at most one section per scope, in its own `setup`, with bound-method Callables. Every round-trip test passes the snapshot through `JSON.stringify` and `JSON.new().parse()`.
- Forbidden: Never let `to_plain` return a `StringName`. Never name an area by path in a transition.
- Guardrail: `area` section ≤ 256 bytes.

---

## Acceptance Criteria

*From ADR-0007 points 3–4 and ADR-0008 point 8, scoped to this story:*

- [ ] `areas.json` loads into an `AreaCatalogue` with the home area's `uid://` path and display name; a non-`uid://` path, a duplicate id or a missing field refuses the data with the field named.
- [ ] The `area` section round-trips through `JSON.stringify` and `JSON.new().parse()`; `new_game` sets the boot area; a `from_plain` naming an unknown area logs it and keeps the loaded one; the worst-case fixture is ≤ 256 bytes.
- [ ] `ResourceLoader.load` of the home area's `uid://` path returns its `PackedScene` (ADR-0007 Verification item 3, editor half; the export half is recorded when the first export runs).

---

## Implementation Notes

- The `area_id` is a `StringName` at run time and a `String` in the section.
- The loading-card picture field is added at the Vertical Slice (story 016).

---

## Out of Scope

- Story 016 and ADR-0012/0013: reading the saved area before loading it (Repack)

---

## Files

- src/scene_flow/area_catalogue.gd
- src/scene_flow/scene_flow.gd
- data/areas.json
- tests/unit/scene_flow/scene_flow_area_catalogue_test.gd
- tests/fixtures/save_registry/area_worst_case.json

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/scene_flow/scene_flow_area_catalogue_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/scene-flow-loading/story-007-area-contract.md`; `production/epics/fish-database-spawn-tables/story-001-data-reader-and-report.md`; `production/epics/save-load/story-001-section-registration.md`
- Unlocks: `production/epics/scene-flow-loading/story-009-boot-and-main-wiring.md`
