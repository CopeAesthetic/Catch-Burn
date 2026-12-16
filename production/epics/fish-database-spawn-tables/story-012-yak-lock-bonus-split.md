# Story 012: YAK LOCK bonus split

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (answer order rule 2; Formula 5)
**Requirement**: `TR-fish-database-spawn-tables-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: The roll is a pure content API with the random source passed in; `yak_legendary_share` is a `REFUSE` knob from `fish_db.json`.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version); APIs LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Knob values come from data.
- Forbidden: Never let a bonus open a rarity the tier hasn't (Pillar 1).
- Guardrail: 0.1 ms per roll.

---

## Acceptance Criteria

*From GDD `design/gdd/fish-database-spawn-tables.md`, scoped to this story (seeded):*

- [ ] **AC-8:** at tier 3 with YAK LOCK bonus due and no Lost Legend due, 10,000 catches are all the pond's Epic or Legendary, each 48–52% at `yak_legendary_share` 0.5.
- [ ] **AC-43:** with the bonus due at tiers 0, 1 and 2, every catch is one that tier ordinarily produces and every result reports the bonus not spent; at tier 4, every catch is Epic or Legendary, each 48–52%, reported spent.
- [ ] **AC-47:** at share 0.8, Legendary is 78–82% and the rest the Epic; a fixture source returning 0.31 for every draw at share 0.5 gives the Epic.

---

## Implementation Notes

- Formula 5: `bonus_catch = Legendary if u ≥ 1 − yak_legendary_share, otherwise Epic` (Epic first in data order). A paid bonus takes three draws: split, entry, weight.

---

## Out of Scope

- Chill Meter & Smoking: when the flag lapses

---

## Files

- src/fish_db/spawn_roll.gd
- tests/unit/fish_db/fish_db_yak_lock_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fish_db/fish_db_yak_lock_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-011-lost-legend-and-spent-flags.md`, `story-014-tier-gates-and-clamped-inputs.md`
- Unlocks: None
