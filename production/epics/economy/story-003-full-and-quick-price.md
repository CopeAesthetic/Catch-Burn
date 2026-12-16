# Story 003: Full price and quick price of a catch

> **Epic**: Economy
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/economy.md` (rules 5, 6; Formulas 1 and 2, Arithmetic)
**Requirement**: `TR-economy-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Price data is JSON under `res://data/`, loaded once into typed read-only records and passed to the system as knobs. Formulas read knobs only; no price constant sits in code. Money is whole cents, compared exactly.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None. Rounding is the GDD's Arithmetic rule (500.5 rounds up to 501; 2,400 not 2,399); fix the rounding function in one place and test the boundary.

**Control Manifest Rules (this layer)**:
- Required: Tuning values come from the validated knobs, never from code constants.
- Forbidden: Never decide what may be bought; pricing never opens a fish, rarity, pond or area.
- Guardrail: none specific to this story (nothing here runs per frame).

---

## Acceptance Criteria

*From GDD `design/gdd/economy.md`, scoped to this story:*

- [ ] **AC-5:** in the first area a Common with wf 0 has full price 200 and wf 0.33 has 233; a trophy Rare with wf 0.97 has 3,564; a Legendary with wf 0.99999 and a trophy in area index 7 has 66,000; junk with a band of 5 to 25 has 15; an area index of 9 (past the table) uses the last `area_mult` (2.75); an Uncommon with wf 0.002 has 501.
- [ ] **AC-6:** a Common of any wf has quick price 100 and a first-sale trophy Legendary 4,000; a Legendary with wf 0 and `sold` k = 0, 1, 2, 5 has full prices 8,000, 4,800, 3,200, 3,200 and quick prices 4,000, 2,400, 1,600, 1,600; an Epic with k = 5 has full price 3,000 (no damper); a Legendary with k = 1 in the first area has quick price exactly 2,400.

---

## Implementation Notes

- Pure functions of the catch's facts (rarity, wf, trophy, pond entry, spoiled) plus the player's `sold` count; the count is passed in, never read from the Log here.
- A spoiled fish is priced at its quick price wherever it is sold (rule 5); junk pays its own value fresh or spoiled.
- The pond entry id missing from the data (AC-19) is covered with `price_box`, story 008, but share the same `price_of(catch)` entry point.

---

## Out of Scope

- Story 004: strain, item and travel prices, and price constancy
- Story 006: the appraised display and the appraise charge
- Story 008: ordering a night's Legendaries

---

## Files

- src/economy/pricing.gd
- tests/unit/economy/economy_catch_price_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/economy/economy_catch_price_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/economy/story-002-tuning-data-and-load-checks.md`
- Unlocks: `story-005-quick-sell.md`, `story-006-appraise-and-spoiled-display.md`, `story-008-price-box-overnight-payout.md`
