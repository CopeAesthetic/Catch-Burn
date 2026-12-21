# Story 016: The missing-rarity term and unknown logged ids

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (Formula 1, missing term; owner decision 2026-11-16)
**Requirement**: `TR-fish-database-spawn-tables-002`, `TR-fish-database-spawn-tables-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: A logged set naming an id the data doesn't know is ignored (point 6); stable ids mean a known id always means the same entry.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version); APIs LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Ids are `StringName`; an unknown id is ignored, never an error.
- Forbidden: None specific.
- Guardrail: 0.1 ms per roll.

---

## Acceptance Criteria

*From GDD `design/gdd/fish-database-spawn-tables.md`, scoped to this story (seeded):*

- [ ] **AC-45:** tier 3 at Lil' Puffin' Pond, Chill state 4, every entry logged but the Legendary: Legendary 25.0–26.4%, Epic 21.0–22.3%; at state 1 with the same set, Legendary 9.5–10.5%.
- [ ] **AC-46:** tier 3, state 4, every entry logged but the Pumpkinseed: Common 37.2–38.6%.
- [ ] **AC-41:** a logged set holding an id that isn't one of the pond's entries gives, over 1,000 catches, the same shares as the request without it.

---

## Implementation Notes

- A rarity is missing when at least one of the pond's entries of that rarity isn't in the logged set; boosted and missing gets `chill_mult` twice (GDD Example 2: Common 37.9%).
- Because the shares must be equal with and without the unknown id, compare with the same seed: the draw sequence must not change.

---

## Out of Scope

- Fishing Log & Unc: building the logged set

---

## Files

- src/fish_db/spawn_roll.gd
- tests/unit/fish_db/fish_db_missing_term_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fish_db/fish_db_missing_term_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-015-formula-1-rarity-odds.md`
- Unlocks: None
