# Story 018: Formula 4: weight and trophies

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (answer order rules 6–7; Formula 4)
**Requirement**: `TR-fish-database-spawn-tables-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: `weight_skew` and `trophy_band` are `REFUSE` knobs; an entry's weight range comes from data (its own, or its species'); the roll is pure with the random source passed in.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version); APIs LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Knob values and weight ranges come from data.
- Forbidden: Never write a weight in code.
- Guardrail: 0.1 ms per roll; re-run story 010's AC-49 once this story lands.

---

## Acceptance Criteria

*From GDD `design/gdd/fish-database-spawn-tables.md`, scoped to this story (seeded):*

- [ ] **AC-24:** 100,000 catches of an entry with range 0.3–1.4 lb are all within 0.3–1.4, with mean weight fraction 0.375–0.395 and 2.9–3.5% trophies.
- [ ] **AC-25:** every trophy has a weight fraction ≥ 0.95 and no non-trophy does.
- [ ] **AC-26:** a fixture source returning 0.5 for every draw, tier 0 at Lil' Puffin' Pond with nothing logged and no lure, gives the Yellow Perch at 0.66 lb (to 0.01).
- [ ] **AC-27:** with Lost Legend due, no catch in 10,000 is a trophy; and AC-49 still passes with the complete roll.

---

## Implementation Notes

- `weight_fraction = u ^ weight_skew`; `weight = min + (max − min) × fraction`; `is_trophy = fraction ≥ 1 − trophy_band and not a Lost Legend`.
- The result carries the weight fraction for later systems (Economy, HUD).

---

## Out of Scope

- HUD & Catch Banner: display units (GDD Open Question 1)

---

## Files

- src/fish_db/spawn_roll.gd
- tests/unit/fish_db/fish_db_weight_trophy_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fish_db/fish_db_weight_trophy_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-017-formula-2-entry-pick-and-lure.md`
- Unlocks: None
