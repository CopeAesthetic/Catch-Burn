# Story 008: price_box and the overnight payout

> **Epic**: Economy
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/economy.md` (rule 8; Edge Cases, missing ids and a removed dropper)
**Requirement**: `TR-economy-003`, `TR-economy-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (Decision 10)
**ADR Decision Summary**: The payout goes through Deliveries. Overnight step 2 is a handler Deliveries registers; it calls Economy's `price_box` (a query), keeps the payout in the box and announces nothing until the player collects. Economy and Day, Night & Sleep exchange nothing directly about the payout. `price_box` changes no wallet.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: The overnight payout goes through Deliveries; its step 2 handler calls Economy's `price_box`.
- Forbidden: Never let Economy and Day, Night & Sleep exchange anything directly about the payout.
- Guardrail: none specific to this story (the 250 ms share is Deliveries' story 010).

---

## Acceptance Criteria

*From GDD `design/gdd/economy.md`, scoped to this story:*

- [ ] **AC-8:** with a fake box holding, in drop order, a fresh Common (wf 0) and a spoiled Rare dropped by A and a fresh trophy Rare (wf 0.97) dropped by B, `price_box` returns A 800 (lines 200 and 600, in drop order) and B 3,564 (one line); `fish_sold(A, …)` is sent twice and `fish_sold(B, …)` once, all before the call returns, and neither wallet has changed; when A then collects through the fake, A's cash rises by 800.
- [ ] **AC-22:** with a fake box holding a plain Legendary of entry L (wf 0, no trophy) and then a trophy Legendary of entry L (wf 0.99), both dropped by A with `sold` for L at 0 in the first area, `price_box` prices the trophy first at 23,920 and the plain one second at 4,800; A's payout lists those two lines in that order with total 28,720, and `fish_sold(A, L)` is sent twice.
- [ ] **AC-19:** a catch whose pond entry id is missing from the data, with saved rarity Rare, wf 0.5 and no trophy, has full price 1,500 (first area); junk whose id is missing sells for 0 and is removed; a box catch whose dropper's record no longer exists pays out to the host and `fish_sold` names the host.

---

## Implementation Notes

- Pricing order is `seq` order, except Legendaries of one entry go highest first (by the price each would get as a first sale; ties in drop order); the payout lines come back in the order priced.
- `fish_sold` is sent for each fish before the next catch is priced, so the second Legendary reads the raised `sold` count.
- The payout is a `Payout` value: ordered lines (catch, price) and a total; one per credited player.
- Economy returns lines for every catch it priced; a catch it refuses (a rarity out of range) is left out and named in the result, so Deliveries keeps it in the box.

---

## Out of Scope

- Deliveries & Drop Box epic: storing the payout, the day tags, the collect
- Story 003: the price functions this calls

---

## Files

- src/economy/economy.gd
- src/economy/payout.gd
- tests/integration/economy/economy_price_box_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/economy/economy_price_box_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/economy/story-001-wallet-add-cash-and-spend.md`, `production/epics/economy/story-003-full-and-quick-price.md`
- Unlocks: Deliveries & Drop Box `story-003-step-2-payout.md` (against the real Economy)
