# Story 005: Place and cancel strain orders

> **Epic**: Deliveries & Drop Box
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/deliveries-drop-box.md` (rules 10, 11)
**Requirement**: `TR-deliveries-drop-box-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Placing an order and cancelling one change shared state, so each is a `GameCommand`; the host-side handler calls Economy's `order_strain` and `add_cash` and nothing else outside such a handler may. Deliveries is built after Economy and calls it; Economy never calls Deliveries.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Economy transactions are `GameCommand`s; only host-side handlers call `add_cash` and `order_strain`.
- Forbidden: Never decide what may be bought or set a price here.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/deliveries-drop-box.md`, scoped to this story:*

- [ ] **AC-12:** with a fake Economy that accepts, P ordering 1,000 mg Reggie flower (paid 1,000) and then 500 mg more (paid 500) has one line with `mg` 1,500 and `paid` 1,500; with Economy refusing (not enough cash, or `can_buy` false) no line is recorded and nothing is charged.
- [ ] **AC-13:** cancelling a line with `paid` 1,500 and cash 0 before the overnight gives cash 1,500 with reason "refund" and removes the line; a cancel arriving during step 1 and another after step 3 are each refused ("Already on its way"), change no cash, and the line arrives at step 3.

---

## Implementation Notes

- One order line per player, strain and form; a line is cancelled whole.
- "Overnight started" is read from the `overnight_started` hub event and cleared when step 3 finishes; a cancel in between is refused, not queued.
- Fake Economy until the Economy epic's story 007 lands; rerun against it then.

---

## Out of Scope

- Story 004: delivering the lines
- Story 007: Jane's gear and food lines
- Story 011: The Guy's tab screen

---

## Files

- src/deliveries/deliveries.gd
- tests/integration/deliveries/deliveries_orders_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/deliveries/deliveries_orders_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/deliveries-drop-box/story-001-drop-and-take-back.md`
- Unlocks: `story-004-step-3-delivery-and-refunds.md`, `story-007-shop-lines-and-per-player-isolation.md`
