# Story 007: order_strain and the first-day order

> **Epic**: Economy
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/economy.md` (rules 3, 11; Pillars 1 and 2)
**Requirement**: `TR-economy-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `order_strain(player, strain, form, mg)` is called by Deliveries only inside a host-side handler. Economy checks Strains' `can_buy`, the `gram_step_mg` step, then charges with `spend`, and returns the price paid or a refusal naming why. Economy never calls Deliveries (it is built earlier).
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: The collect and the order are host-side handlers; only they call Economy's money methods.
- Forbidden: Never decide what may be bought (Strains' `can_buy` does); never call a module built later.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/economy.md`, scoped to this story:*

- [ ] **AC-3:** with a fake Strains whose `can_buy` is false and cash 100,000 a Reggie order is refused and cash is unchanged; with `can_buy` true the order is placed and charged.
- [ ] **AC-20:** a new player with 0 cash and Reggie unlocked, who Quick Sells 20 Commons and then orders 2,000 mg of Reggie flower, has the order placed and cash 0.

---

## Implementation Notes

- Refusal result is a small `OrderResult` (ok flag, `paid`, reason); the reasons used by the screen are "not unlocked", "bad amount", "Not enough cash".
- The step check and `can_buy` run before `spend`, so a refused order never touches the wallet.
- AC-20 is the Pillar 2 check: 20 × 100 = 2,000 exactly buys the 2,000 order. It uses the real quick-sell and price functions with a fake stringer.

---

## Out of Scope

- Deliveries & Drop Box epic: the order line, cancel and refund
- Story 004: the strain price formula

---

## Files

- src/economy/economy.gd
- src/economy/order_result.gd
- tests/integration/economy/economy_strain_order_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/economy/economy_strain_order_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/economy/story-001-wallet-add-cash-and-spend.md`, `production/epics/economy/story-004-strain-item-and-travel-prices.md`, `production/epics/economy/story-005-quick-sell.md`
- Unlocks: Deliveries & Drop Box `story-005-orders-and-cancel.md` (against the real Economy)
