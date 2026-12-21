# Story 006: Pond coverage and caster budget checks (Formula 3)

> **Epic**: Shade Sweet Spots
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/shade-sweet-spots.md` (rules 1, 9; Formula 3)
**Requirement**: `TR-shade-sweet-spots-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions
**ADR Decision Summary**: Caster markers live in the pond's scene (area root), and the area check runs when an area loads and in CI over every area scene, reporting by name. Shade's scene check is the offline union and area computation (Formula 3); wedges are not unioned at run time.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0007)
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Area facts are read after `add_child`; the check reports by area and pond name.
- Forbidden: Never repair a failed scene check.
- Guardrail: none specific to this story (the check runs offline).

---

## Acceptance Criteria

*From GDD `design/gdd/shade-sweet-spots.md`, scoped to this story:*

- [ ] **AC-10:** on Lil' Puffin' Pond at every half hour from 06:00 to 20:30, shade on water is at least 300 m² and no 2 m grid water point is farther than 45 m from shade; a test pond with all casters on one bank fails naming the hour and the farthest point; the sketch-pond fixture with bank trees only fails and with its nine water casters added passes all 30 samples; a pond overriding `max_shade_distance_m` to 120 m fails naming the pond and the value.
- [ ] **AC-16:** a test pond with 129 casters (`max_casters` 128) fails the check naming the pond and the count; a caster flagged as the dock with the flag off casts nothing, and with the flag on casts like any caster.

---

## Implementation Notes

- `ShadeSceneCheck.run(pond, knobs) -> report` does the polygon union offline (`Geometry2D.merge_polygons`); a story-level note records its cost on the M1 Mac.
- Per-pond overrides (`min_shade_area_m2`, `max_shade_distance_m`) are checked against the safe ranges in Tuning Knobs.
- Dock and shack caster flags are off by default (Open Question 3).

---

## Out of Scope

- Level design of the real pond's casters (content)

---

## Files

- src/shade/shade_scene_check.gd
- tests/integration/shade/shade_scene_check_test.gd
- tests/fixtures/shade/

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/shade/shade_scene_check_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/shade-sweet-spots/story-002-shade-test-and-water.md`, `story-007-config-knobs.md`, `production/epics/scene-flow-loading/story-007-area-contract.md`
- Unlocks: None
