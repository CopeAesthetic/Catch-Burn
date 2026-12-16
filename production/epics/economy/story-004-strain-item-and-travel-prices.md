# Story 004: Strain, item and travel prices; prices never move

> **Epic**: Economy
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/economy.md` (rules 11–14; Formulas 4, 5, 6)
**Requirement**: `TR-economy-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Price data is JSON under `res://data/`, validated at build step 3 and read through knobs. Gear and strain ids are stable `StringName`s; a price reads the content record's tier or rarity and the tuning tables, never a hardcoded figure.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Tuning values come from the validated knobs; the strain catalogue is read after Fish DB.
- Forbidden: Never decide what may be bought: eligibility is Strains' `can_buy`, the shop's stock and Travel's.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/economy.md`, scoped to this story:*

- [ ] **AC-12:** in the first area 2,000 mg of Reggie flower costs 2,000 and 1,000 mg of Top Shelf concentrate 10,500; in area index 7, 1,000 mg of Straight Fire concentrate costs 49,500; an order of 700 mg (not a multiple of `gram_step_mg` 500) is refused; with cash 1,999 a 2,000 order places nothing and leaves cash unchanged.
- [ ] **AC-13:** from the starting data an Uncommon rod costs 6,000, a Rare line 7,500, an item with `price_override` 500,000 costs 500,000, Frozen Burrito 575, Instant Ramen 450 and a beer 200.
- [ ] **AC-14:** with a fake Travel that allows the purchase, the picture of a first-area pond costs 25,000, a ticket to area index 1 costs 125,000 and a picture in area index 7 costs 68,750; with Travel refusing, nothing is charged.
- [ ] **AC-15:** the same catch priced at 06:00 and 23:30, on day 1 and day 40, Sober and under YAK LOCKED, has identical full and quick prices.

---

## Implementation Notes

- AC-12's "no order is placed" half is the refusal path of `order_strain` (story 007); here assert only the price and step check functions and that a failed `spend` places nothing.
- Prices take no clock, day, Chill, weather or player-count input; AC-15 is a signature check as much as a value check (pass different fake clock and state, assert equal).
- Travel and Jane are Alpha and not designed: fake both; the price functions are the whole deliverable.

---

## Out of Scope

- Story 007: `order_strain`'s `can_buy` check and charge
- Pond & Area Travel and Shop (Jane) epics: eligibility and stock

---

## Files

- src/economy/pricing.gd
- tests/unit/economy/economy_item_price_test.gd
- tests/unit/economy/economy_price_constancy_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/economy/economy_item_price_test.gd` and `economy_price_constancy_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/economy/story-002-tuning-data-and-load-checks.md`, `production/epics/economy/story-003-full-and-quick-price.md` (AC-15 reuses its catch pricing)
- Unlocks: `story-007-strain-orders.md`
