# Story 015: Formula 1: rarity odds and the Chill bonus

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (Formula 1)
**Requirement**: `TR-fish-database-spawn-tables-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: `base_weight` per tier and rarity, the boost flags and `state_bonus` come from `fish_db.json`; the roll is pure with the random source passed in.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version); APIs LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Knob values come from data.
- Forbidden: Never write a weight in code.
- Guardrail: 0.1 ms per roll.

---

## Acceptance Criteria

*From GDD `design/gdd/fish-database-spawn-tables.md`, scoped to this story (seeded, empty logged set):*

- [ ] **AC-17:** tier 3, Chill state 1: Legendary 9.5–10.5%, Epic 15.4–16.6% over 100,000. **AC-18:** Chill state 4: Legendary 14.9–15.9%, Epic 24.0–25.2%.
- [ ] **AC-19:** tier 1 with Chill state 0 gives Uncommon 39–41% (treated as 1); with 9, 55–57% (treated as 4).
- [ ] **AC-31:** tier 2: Rare 29–31% at state 1, 44–46% at state 4.
- [ ] **AC-32:** tier 4: Legendary 17–19% at state 1; at state 4 Legendary 20.6–22.6%, Epic 25.4–27.4%, Rare 29–31%.

---

## Implementation Notes

- `chill_mult = 1 + state_bonus × (chill_state − 1)`; `effective_weight(r) = base_weight[tier][r] × (chill_mult if boosted) × (chill_mult if missing)`; chance = weight / sum over opened rarities.
- With an empty logged set every rarity is missing, so the missing term cancels; story 016 tests the partial case.
- Write the weights as a pure static function and unit-test it on the GDD's Example 1 (Legendary 15.4%, Epic 24.6%) before the seeded runs.

---

## Out of Scope

- Story 016: the missing term with a partial log

---

## Files

- src/fish_db/spawn_roll.gd
- tests/unit/fish_db/fish_db_rarity_odds_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fish_db/fish_db_rarity_odds_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-014-tier-gates-and-clamped-inputs.md`
- Unlocks: `production/epics/fish-database-spawn-tables/story-016-missing-term-and-unknown-ids.md`
