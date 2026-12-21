# Story 011: Lost Legend due and spent flags

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (answer order rules 1–2; the catch result's flag spent)
**Requirement**: `TR-fish-database-spawn-tables-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: The roll is a pure content API with the random source passed in; it reads only its own data and the request.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version); APIs LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: The random source is passed in.
- Forbidden: Never let the roll call another system.
- Guardrail: 0.1 ms per roll (story 010).

---

## Acceptance Criteria

*From GDD `design/gdd/fish-database-spawn-tables.md`, scoped to this story (seeded):*

- [ ] **AC-7:** with Lost Legend due at Lil' Puffin' Pond, at any tier, 100 catches are all the Silver Trout.
- [ ] **AC-9:** with both flags raised, one catch is the Lost Legend and the YAK LOCK bonus is reported as not spent.
- [ ] **AC-37:** at tier 3 with YAK LOCK bonus due and no Lost Legend due, one catch reports the YAK LOCK bonus spent; with neither flag it reports no flag spent.

---

## Implementation Notes

- Lost Legend due takes two draws: entry, weight (Draws, in order). A Lost Legend is never a trophy (story 018 tests it).

---

## Out of Scope

- Story 012: the Epic-or-Legendary split
- Chill Meter & Smoking and Lost Legends: raising and lowering the flags

---

## Files

- src/fish_db/spawn_roll.gd
- tests/unit/fish_db/fish_db_lost_legend_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fish_db/fish_db_lost_legend_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-010-catch-request-and-roll-budget.md`
- Unlocks: `production/epics/fish-database-spawn-tables/story-012-yak-lock-bonus-split.md`
