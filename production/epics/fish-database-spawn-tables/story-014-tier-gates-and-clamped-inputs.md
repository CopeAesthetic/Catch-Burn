# Story 014: What each tier opens; clamped inputs

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (answer order rule 4; Edge Cases on caller inputs)
**Requirement**: `TR-fish-database-spawn-tables-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Which rarities a tier opens is a closed rule table in code (the Pillar 1 gate); the caller's tier, Chill state and lure bias are clamped at run time, not refused.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version); APIs LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Closed rule tables from a GDD may be in code.
- Forbidden: Never let data or gear widen what a tier opens.
- Guardrail: 0.1 ms per roll.

---

## Acceptance Criteria

*From GDD `design/gdd/fish-database-spawn-tables.md`, scoped to this story (seeded):*

- [ ] **AC-14:** at tier 1 at any Chill state, 10,000 catches are all Common or Uncommon, with no junk and no Lost Legend.
- [ ] **AC-15:** at tier 2, all are Common, Uncommon or Rare.
- [ ] **AC-16:** at tier 3 or 4, every rarity from Common to Legendary appears at least once and no Lost Legend appears.
- [ ] **AC-33:** tier −1 behaves as tier 0 (Common or junk); tier 9 at Chill state 1 behaves as tier 4 (Legendary 17–19% over 100,000).

---

## Implementation Notes

- Junk never bites under a strain, and a Lost Legend never comes from the tier roll, Straight Fire included.

---

## Out of Scope

- Story 015: the odds within the opened rarities

---

## Files

- src/fish_db/spawn_roll.gd
- tests/unit/fish_db/fish_db_tier_gates_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fish_db/fish_db_tier_gates_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-010-catch-request-and-roll-budget.md`
- Unlocks: `story-012-yak-lock-bonus-split.md`, `story-015-formula-1-rarity-odds.md` (in `production/epics/fish-database-spawn-tables/`)
