# Story 005: The water test against Shade Sweet Spots

> **Epic**: Casting & Tangle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/casting-tangle.md` (rules 6, 8)
**Requirement**: `TR-casting-tangle-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Casting reaches Bite Timing by the event `line_landed`; Shade Sweet Spots' `is_water` is a query on an earlier module. A tangled line sends nothing to Bite Timing, so Shade is never asked about the bank. The module never keeps a copy of the pond's outline.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: The catch chain follows ADR-0003 D2: Casting to Bite Timing by `line_landed`.
- Forbidden: Never hold the outline; never ask Shade about a tangled point.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/casting-tangle.md`, scoped to this story:*

- [ ] **AC-12:** with the pond fixture holding an island and the dock, a line landing on the island or the dock tangles; two points 0.01 m either side of the shore agree with Shade Sweet Spots' `is_water` for the same points, and the fake records that this system called that function and kept no copy of the outline.
- [ ] **AC-13:** a cast landing on water gives a fake Bite Timing `line_landed` with the point; a cast that tangles gives it nothing, so Shade is never asked about the bank (Shade Sweet Spots rule 7).

---

## Implementation Notes

- A cast from the berth toward the dock must tangle; the pond scene's outline must leave the dock footprint out (GDD Open Question 4, a level-design task).
- The Shade epic's stories are not created yet: build the fixture with a fake Shade holding a polygon outline and re-run against the real one when it lands.

---

## Out of Scope

- Shade Sweet Spots epic: the outline and `is_water`
- Bite Timing epic: what it does on `line_landed`

---

## Files

- tests/integration/casting_tangle/casting_tangle_water_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/casting_tangle/casting_tangle_water_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/casting-tangle/story-004-flight-and-water-test.md`; the Shade Sweet Spots epic for `is_water` (stories not yet created: use a fake)
- Unlocks: None
