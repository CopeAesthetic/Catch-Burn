# Story 002: The shade test, water and the outline (Formula 2)

> **Epic**: Shade Sweet Spots
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/shade-sweet-spots.md` (rule 3; Formula 2)
**Requirement**: `TR-shade-sweet-spots-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (with ADR-0007 for the pond's scene data)
**ADR Decision Summary**: `is_water(p)` reads the pond's one water outline (a polygon with islands as holes) from the area's scene data; Casting & Tangle decides a tangle with the same call, so the two never disagree at the shoreline. `in_shade(p)` is true inside any wedge and on the water. Both are side-effect-free direct calls.
**ADR Version**: 2026-12-14 (ADR-0003); 2026-12-16 (ADR-0007)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: `Geometry2D.is_point_in_polygon` may be used for the outline; check its edge behaviour at the boundary and record it, since the wedge edge needs `edge_epsilon_m`.

**Control Manifest Rules (this layer)**:
- Required: Read area facts from the area's scene data after `add_child`; queries are side-effect-free.
- Forbidden: Never union or clip wedges per frame (story 008 hands raw quads).
- Guardrail: ≤ 0.2 ms with 128 casters and 100 tests a frame.

---

## Acceptance Criteria

*From GDD `design/gdd/shade-sweet-spots.md`, scoped to this story:*

- [ ] **AC-4:** with the caster at 09:00 (`w(10)` about 1.816 m) and `edge_epsilon_m` 0.0001, points at (along 10 m, across 1.5 m), (10, 1.9), (10, `w(10) − 0.001`), (10, `w(10)` built in the wedge's own frame then rotated to world space) and (10, `w(10) + 0.001`) test true, false, true, true, false; the same holds with `pond_north_deg` 37°.
- [ ] **AC-5:** a caster whose wedge covers land and water gives false for a land point under it and true for a water point; two overlapping wedges give true in the overlap.
- [ ] **AC-17:** a wedge crossing the shoreline of a pond with an island in its outline gives `in_shade` true only for the water point, false for the bank and the island.

---

## Implementation Notes

- Build the test point in the wedge's own frame and compare with `w(along)` plus `edge_epsilon_m`, so rotation error cannot flip the edge.
- `is_water` is exposed on its own for Casting & Tangle.
- Fixtures: a flat test pond with an outline polygon, one island hole and single casters.

---

## Out of Scope

- Story 003: night and the clock
- Story 004: when Bite Timing asks

---

## Files

- src/shade/shade_sweet_spots.gd
- src/shade/water_outline.gd
- tests/unit/shade/shade_test_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/shade/shade_test_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/shade-sweet-spots/story-001-wedge-geometry-and-caster-checks.md`
- Unlocks: `story-003-night-clock-and-continuity.md`, `story-004-landing-test-and-held-answer.md`, `story-008-wedge-quad-handoff.md`
