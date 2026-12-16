# Story 013: Sober catches and junk

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (answer order rule 3; Formula 3)
**Requirement**: `TR-fish-database-spawn-tables-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: The roll is a pure content API with the random source passed in; `junk_chance` is a `REFUSE` knob; a pond's junk pool is the shared list plus its area's list, in data order.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version); APIs LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Ordered content (junk in a pool) is a JSON array and picks run in data order.
- Forbidden: Never write a junk item in code.
- Guardrail: 0.1 ms per roll.

---

## Acceptance Criteria

*From GDD `design/gdd/fish-database-spawn-tables.md`, scoped to this story (seeded):*

- [ ] **AC-10:** at tier 0 with none of the pond's Commons logged and `junk_chance` 0.4, 10,000 catches include no junk and are all Commons of that pond.
- [ ] **AC-11:** with all three Commons logged, 38–42% are junk and the rest Commons; **AC-12:** at `junk_chance` 0.8, 78–82% are junk.
- [ ] **AC-13:** using a fixture with regional junk, a North East pond's 10,000 junk catches are all from the shared or North East lists.
- [ ] Junk carries no weight and no trophy flag (AC-27, junk part).

---

## Implementation Notes

- Formula 3: `is_junk = tier 0 and all three Commons logged and u < junk_chance`; the item is then picked with equal chance from the pool. Draws: junk check (only when all Commons are logged), then the junk item, or entry and weight.
- Tier 0 also covers a strain from another pond (Open Question 4, resolved: effective tier 0); Bite Timing passes the tier.

---

## Out of Scope

- Story 017: the entry pick among Commons (Formula 2)

---

## Files

- src/fish_db/spawn_roll.gd
- tests/unit/fish_db/fish_db_sober_junk_test.gd
- tests/fixtures/data/fish_db/regional_junk/

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fish_db/fish_db_sober_junk_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-010-catch-request-and-roll-budget.md`
- Unlocks: None
