# Story 004: Step 3, arrivals and refunds

> **Epic**: Deliveries & Drop Box
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/deliveries-drop-box.md` (rule 6; Edge Cases, retired strain and removed guest)
**Requirement**: `TR-deliveries-drop-box-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Overnight step 3 is a handler Deliveries registers; it runs on the host. `item_received(player, item)` is a typed hub event sent once per arrival. Deliveries never calls the Fishing Log; the Log listens.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Overnight steps are registered handlers; shared-state changes run host-side.
- Forbidden: Never call a module built later; never write another module's section.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/deliveries-drop-box.md`, scoped to this story:*

- [ ] **AC-7:** with P's 2,000 mg Reggie flower order placed at 06:30 and Q's 500 mg Reggie concentrate order placed in the midnight grace, step 3 gives each an arrived item with the line's strain, form and `mg`, leaves no pending lines, and sends `item_received` once for P's and once for Q's.
- [ ] **AC-19:** a pending order naming a strain the data no longer has adds its `paid` to the owner's waiting payout as one refund line and nothing arrives; when a guest G's record is removed by `guest_record_cap`, G's order line, waiting payout and arrival are discarded and logged in a debug build, G's boxed catch stays with its `seq`, and at the next step 2 its sale line is stored in the host's waiting payout.

---

## Implementation Notes

- Every pending order is due at the next overnight whatever the day it was placed; none is ever late.
- The retired-strain check reads the validated content (ADR-0004's records); never repair or substitute.
- Guest removal arrives from Save/Load's record cap; until that exists, drive the handler with a fake removal call.

---

## Out of Scope

- Story 005: placing and cancelling orders
- Story 006: collect-time re-check of retired items

---

## Files

- src/deliveries/deliveries.gd
- tests/integration/deliveries/deliveries_step3_arrivals_test.gd
- tests/unit/deliveries/deliveries_removed_guest_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/deliveries/deliveries_step3_arrivals_test.gd` — must exist and pass (AC-19 may sit in the unit file)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/deliveries-drop-box/story-003-step-2-payout.md`, `production/epics/deliveries-drop-box/story-005-orders-and-cancel.md` (order lines exist to deliver)
- Unlocks: `story-006-collect-all.md`, `story-010-conservation-and-overnight-budget.md`
