# Story 001: Wedge geometry and caster load checks (Formula 1)

> **Epic**: Shade Sweet Spots
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/shade-sweet-spots.md` (rules 1, 2, 4; Formula 1)
**Requirement**: `TR-shade-sweet-spots-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Shade is a query module: `is_water`, `in_shade` and `sun_direction` are direct calls (side-effect free, one receiver) to a module earlier in the build order. The wedge is a pure function of the casters, `pond_north_deg` and `time_of_day`; the module keeps no state between calls except the pond's data.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Pure maths on `Vector2`/`PackedVector2Array`; no physics or rendering API.

**Control Manifest Rules (this layer)**:
- Required: Dependency injection over singletons; the sun comes from Retro Rendering's `sun_direction(time_of_day)`, injected (a fake in tests).
- Forbidden: Never write a knob or a caster value in code.
- Guardrail: ≤ 0.2 ms with 128 casters and 100 tests a frame (story 010).

---

## Acceptance Criteria

*From GDD `design/gdd/shade-sweet-spots.md`, scoped to this story:*

- [ ] **AC-1:** a caster with `h` 12 m and `cw` 6 m has wedge lengths 7.5, 15.2, 21.2 and 38.0 m (±0.1) at 13:30, 09:00, 19:00 and 06:00, and a 13:30 area of 31.5 m² (±0.2).
- [ ] **AC-2:** the same caster's wedge at 09:00 and 19:00 points away from the sun's azimuth (west of north in the morning, east of north in the evening) with base half-width 3.0 m and tip half-width 1.2 m.
- [ ] **AC-3:** a caster with `h` 0.4 m, one with `cw` 0, one with `h` 41 m, one with `cw` 16 m, or a `tip_ratio` of 1.5 is refused at pond load with a message naming the caster or knob.

---

## Implementation Notes

- `shade_wedge(caster, sun, knobs)` returns a four-point quad (base left, base right, tip right, tip left) in water-plane metres; `L = min(shadow_max_m, h / tan(el))`.
- +X east, −Z north as Retro Rendering Formula 2; apply `pond_north_deg` once.
- Test with a fake sun path (`night_start_hour` 21.0), a flat test pond and `pond_north_deg` 0.

---

## Out of Scope

- Story 002: the shade test
- Story 007: the knob schema (this story reads knobs as a plain dictionary)

---

## Files

- src/shade/shade_wedge.gd
- src/shade/shade_caster.gd
- tests/unit/shade/shade_wedge_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/shade/shade_wedge_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None (test setup from `/test-setup`; the sun is a fake until Retro Rendering's stories exist, `production/epics/retro-rendering/EPIC.md`)
- Unlocks: `story-002-shade-test-and-water.md`, `story-003-night-clock-and-continuity.md`
