# Story 003: No shade at night, the stopped clock and smooth movement

> **Epic**: Shade Sweet Spots
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/shade-sweet-spots.md` (rules 4, 5, 6)
**Requirement**: `TR-shade-sweet-spots-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Day, Night & Sleep publishes `time_of_day`, `phase` and `is_night` as queries; Shade reads them by direct call (built earlier). Shade holds no clock of its own, so it stops when the clock stops.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Read the clock through Day, Night & Sleep's published values; never keep a private clock.
- Forbidden: Never call a module built later.
- Guardrail: ≤ 0.2 ms with 128 casters and 100 tests a frame.

---

## Acceptance Criteria

*From GDD `design/gdd/shade-sweet-spots.md`, scoped to this story:*

- [ ] **AC-6:** while `is_night` is true every test is false and no shape is returned; the last frame before `night_start_hour` (21:00) returns the wedges and the first frame after returns none, in one frame with no fade; at 06:00 of the new day shapes return.
- [ ] **AC-8:** computing a caster's wedge every game minute from 06:00 to 20:59, its tip moves no more than 1.0 m and its direction no more than 0.5° between consecutive minutes.
- [ ] **AC-15:** with the clock stopped at 10:00, shapes requested at two different real times are identical; when the clock resumes they move on from where they stopped.

---

## Implementation Notes

- `is_night` is Day, Night & Sleep's value, which turns true at the first warning (180 real seconds before midnight), so night here starts then.
- Use a fake clock publishing `time_of_day` and `is_night`.

---

## Out of Scope

- The drawn cut at night (story 009)

---

## Files

- src/shade/shade_sweet_spots.gd
- tests/unit/shade/shade_night_and_clock_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/shade/shade_night_and_clock_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/shade-sweet-spots/story-002-shade-test-and-water.md`, `production/epics/day-night-sleep/story-003-phases-and-published-values.md`
- Unlocks: `story-004-landing-test-and-held-answer.md`
