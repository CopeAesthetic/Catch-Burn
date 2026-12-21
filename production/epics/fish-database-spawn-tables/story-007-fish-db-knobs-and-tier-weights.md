# Story 007: Fish DB knobs and tier weights

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (data rules 6 and 8, Tuning Knobs)
**Requirement**: `TR-fish-database-spawn-tables-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Fish DB declares `knob_schema()` with policy `REFUSE` and the GDD's ranges; values live in `res://data/tuning/fish_db.json`. Which rarities a tier opens is a fixed rule table in code (the Pillar 1 gate, so data cannot widen it); the `base_weight` per tier and rarity and the boost flags are data.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version); APIs LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Each system declares `knob_schema()`. Safe ranges and closed rule tables from a GDD may be in code.
- Forbidden: Never write a gameplay value (a weight, a chance) in code.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/fish-database-spawn-tables.md`, scoped to this story:*

- [ ] **AC-35:** with exactly one knob out of range (`state_bonus` 0.01, `new_entry_bias` 0.5, `lure_bias_cap` 5, `junk_chance` 1.0, `weight_skew` 0.5, `trophy_band` 0.5, `yak_legendary_share` 0.9, or an opened rarity's `base_weight` 101), the load fails, naming that knob (for `base_weight`, the tier and rarity).
- [ ] **AC-36:** a rarity a tier opens with `base_weight` 0 or none, or a rarity a tier doesn't open with a weight, fails, naming the tier and rarity.
- [ ] The shipped `fish_db.json` holds the GDD's starting values (Formula 1's table, `state_bonus` 0.3, `new_entry_bias` 2, `lure_bias_cap` 3, `junk_chance` 0.4, `weight_skew` 1.6, `trophy_band` 0.05, `yak_legendary_share` 0.5) and loads.

---

## Implementation Notes

- Ranges (data rule 8): `state_bonus` 0.05–1.0, `new_entry_bias` 1–5, `lure_bias_cap` 1–4, `junk_chance` 0–0.8, `weight_skew` 1–3, `trophy_band` 0.01–0.20, `yak_legendary_share` 0.2–0.8, `base_weight` 1–100.
- The tier-opens table (tier 1: Common, Uncommon; 2: + Rare; 3 and 4: Common to Legendary) is the code-side rule; boost flags are data.
- `base_weight` is a table, not a flat knob: validate it with a small Fish DB check alongside `KnobSchema`, naming tier and rarity.

---

## Out of Scope

- Stories 014–015: using the weights in the roll

---

## Files

- src/fish_db/fish_db.gd
- data/tuning/fish_db.json
- tests/unit/fish_db/fish_db_knobs_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fish_db/fish_db_knobs_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-002-knob-schema.md`
- Unlocks: `production/epics/fish-database-spawn-tables/story-010-catch-request-and-roll-budget.md`
