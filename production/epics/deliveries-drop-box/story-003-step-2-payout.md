# Story 003: Step 2, the payout

> **Epic**: Deliveries & Drop Box
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/deliveries-drop-box.md` (rule 5; Edge Cases)
**Requirement**: `TR-deliveries-drop-box-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (Decision 10)
**ADR Decision Summary**: Overnight step 2 is a handler Deliveries registers with Day, Night & Sleep. It calls Economy's `price_box` (a query), keeps the payout in the box and announces nothing until the player collects. Overnight steps run on the host. Economy and Day, Night & Sleep exchange nothing directly about the payout.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: The overnight payout goes through Deliveries: its step 2 handler calls Economy's `price_box`.
- Forbidden: Never let Economy and Day, Night & Sleep exchange anything directly about the payout.
- Guardrail: none specific to this story (the 250 ms share is story 010).

---

## Acceptance Criteria

*From GDD `design/gdd/deliveries-drop-box.md`, scoped to this story:*

- [ ] **AC-5:** with a box holding, in `seq` order, a fresh Common (wf 0) and a spoiled Rare dropped by A, and a fresh trophy Rare (wf 0.97) dropped by B, step 2 gives A a waiting payout with lines 200 and 600 (total 800) and B one line 3,564, empties the box of catches, changes no wallet, tags each line with the day number and keeps each player's lines in the order Economy returned them; when Economy returns a payout for the host because the dropper's record is gone, it is stored under the host.
- [ ] **AC-6:** with a boxed catch of rarity 7 and another valid catch, step 2 pays the valid one, leaves the bad one in the box with its `seq` and lets its dropper take it back; with an empty box step 2 changes nothing.

---

## Implementation Notes

- Hand Economy the box in `seq` order with droppers; remove from the box exactly the catches Economy priced (it names the ones it refused).
- A waiting payout holds sale lines and refund lines (story 004); store a line type and the day number on each.
- Fake Economy (`price_box` returning fixed payouts) until the Economy epic's story 008 lands; rerun against it then.
- Register the step 2 handler in `setup`, in the slot Day, Night & Sleep exposes.

---

## Out of Scope

- Economy epic story 008: the pricing and `fish_sold`
- Story 006: collecting the payout

---

## Files

- src/deliveries/deliveries.gd
- tests/integration/deliveries/deliveries_step2_payout_test.gd
- tests/unit/deliveries/deliveries_step2_edge_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/deliveries/deliveries_step2_payout_test.gd` — must exist and pass (AC-6 may sit in the unit file)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/deliveries-drop-box/story-001-drop-and-take-back.md`, `production/epics/deliveries-drop-box/story-002-overnight-spoilage-and-blackout.md`
- Unlocks: `story-006-collect-all.md`, `story-010-conservation-and-overnight-budget.md`
