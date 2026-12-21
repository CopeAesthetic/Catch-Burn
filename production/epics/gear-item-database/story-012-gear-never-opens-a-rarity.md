# Story 012: Gear never opens a rarity (Pillar 1)

> **Epic**: Gear & Item Database
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/gear-item-database.md` (Core Rules "Rarity is a label, never a gate"; Pillar 1)
**Requirement**: `TR-gear-item-database-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Gear owns the stat-key list and no key touches Fish DB's rarity inputs; the Fish DB is a pure content API with the random source passed in, and takes a lure's tag and bias in the catch request only to pick an entry within an open rarity.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: 100,000 seeded catches per case; check the run time on the M1 Mac and cut the matrix, not the sample count, if it is too slow.

**Control Manifest Rules (this layer)**:
- Required: Dice come from a passed or injected seeded source; same seed, same results.
- Forbidden: Never make a test depend on wall-clock or an unseeded random.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/gear-item-database.md`, scoped to this story:*

- [ ] **AC-23:** at tier 3, Lil' Puffin' Pond, an empty logged set and no flag raised, 100,000 seeded catches requested once with no gear and once with each rod, lure, smoking item and the Gas Mask in turn, at Chill state 1 and at state 4, keep Legendary and Epic inside Fish DB's bands (state 1: 9.5–10.5% and 15.4–16.6%; state 4: 14.9–15.9% and 24.0–25.2%).
- [ ] **AC-26:** at tier 1, 10,000 seeded catches requested with each lure and each smoking item equipped in turn are all Common or Uncommon.

---

## Implementation Notes

- Gear changes odds only through the Chill state; the test passes the Chill state as a request input, so the Gear resolve is exercised for each loadout and the rarity result is read from Fish DB.
- Items come from a fixture catalogue covering every rod, lure and smoking item, since Open Question 2 leaves numbers for some.
- The fixture Fish Database tag list is the one used in story 003.

---

## Out of Scope

- Chill Meter & Smoking: the Chill state's rules
- Fish DB: the odds themselves (its stories 015 and 017)

---

## Files

- tests/integration/gear_db/gear_db_pillar_one_test.gd
- tests/fixtures/data/gear_db/

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/gear_db/gear_db_pillar_one_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/gear-item-database/story-009-loadouts-ladders-rods-and-players.md`, `production/epics/fish-database-spawn-tables/story-015-formula-1-rarity-odds.md`, `production/epics/fish-database-spawn-tables/story-017-formula-2-entry-pick-and-lure.md`
- Unlocks: None
