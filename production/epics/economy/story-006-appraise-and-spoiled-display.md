# Story 006: Appraise and what the sell screen offers

> **Epic**: Economy
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/economy.md` (rules 9, 10; Formula 3; Edge Cases)
**Requirement**: `TR-economy-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Appraise is a shared-state change (a wallet charge and a flag on a catch), so it is a `GameCommand` run by the host: `spend` the fee, then set the appraised flag on the catch through Inventory & Storage. The sell screen reads a plain data record of offers; Economy never draws it.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Economy transactions are `GameCommand`s; the fee comes from the validated knobs.
- Forbidden: Never call `spend` outside a host-side command handler.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/economy.md`, scoped to this story:*

- [ ] **AC-9:** a fresh unappraised trophy Legendary with cash 1,000 offers its quick price (4,000) and no full price; appraising it leaves cash 500, the appraised flag true and the full price offered too; with cash 400 the appraisal is refused and nothing changes; junk or a spoiled fish is not offered Appraise.
- [ ] **AC-10:** an appraised Legendary of entry L showing full price 8,000 at k = 0 shows 4,800 after another fish of entry L is sold by the same player.
- [ ] **AC-24:** marking a fresh appraised fish spoiled leaves the sell screen offering only its quick price, no Appraise, and the appraised flag still true.

---

## Implementation Notes

- `offers(player, catch) -> SellOffer` returns the quick price, the optional full price, and `can_appraise`; computed when shown (rule 10), never cached on the catch.
- A refused appraisal returns a reason ("Not enough cash") for the screen; nothing changes.
- Fakes for the stringer's appraised flag setter and the Log's `sold` count.

---

## Out of Scope

- Story 005: Quick Sell
- Story 010: drawing the offers on the stand-in screen

---

## Files

- src/economy/economy.gd
- src/economy/sell_offer.gd
- tests/unit/economy/economy_appraise_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/economy/economy_appraise_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/economy/story-001-wallet-add-cash-and-spend.md`, `production/epics/economy/story-002-tuning-data-and-load-checks.md`, `production/epics/economy/story-003-full-and-quick-price.md`
- Unlocks: `story-010-stand-in-sell-screen.md`
