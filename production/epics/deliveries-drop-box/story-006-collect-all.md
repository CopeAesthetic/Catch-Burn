# Story 006: Collect all

> **Epic**: Deliveries & Drop Box
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/deliveries-drop-box.md` (rules 8, 9; Edge Cases)
**Requirement**: `TR-deliveries-drop-box-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (Decision 10)
**ADR Decision Summary**: The collect is a `GameCommand` that Deliveries handles; only that host-side handler calls Economy's `add_cash`, which announces `cash_changed`. A collect is one host step, so a save holds it all before or all after.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: The collect is a `GameCommand` handled by Deliveries; only that handler calls `add_cash`.
- Forbidden: Never call `add_cash` outside a host-side handler.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/deliveries-drop-box.md`, scoped to this story:*

- [ ] **AC-9:** P with waiting payouts of 300 (day 3) and 500 (day 4), arrived 2,000 mg Reggie flower and 500 mg Reggie concentrate, and cash 100, collecting has cash 900, a dresser holding both strains (`add_home` twice), P's waiting records empty and Q's unchanged; with nothing waiting the prompt reads "Open" and Collect is not offered, with something waiting it reads "Collect".
- [ ] **AC-10:** P with a waiting sale total of 300, a refund line of 1,000 and two arrivals (the second naming a strain the data no longer has, `paid` 500), and cash 0, collecting delivers the first arrival and not the second, calls `add_cash` with 300 and reason "payout" and with 1,500 and reason "refund", ends at cash 1,800 and clears P's waiting records; a wallet at `cash_max` − 100 with a waiting total of 500 ends at `cash_max` with the items delivered and the records cleared.
- [ ] **AC-11:** P not collecting on two mornings has the second payout's lines added to the first, each tagged with its day, and nothing expired.

---

## Implementation Notes

- Order inside one collect: check each arrival against the data, then `add_home` or `add_gear` per delivered item, then `add_cash` for the sale total, then for any refund total, then clear.
- None of the calls can fail (dresser and fridge are unlimited; `add_cash` holds at `cash_max`), so the collect always completes.
- The "Open" or "Collect" prompt text is an owner answer for the interactable (story 008); expose `has_waiting(player)`.
- Fakes for `add_home`, `add_gear` and Economy's `add_cash` until those epics land.

---

## Out of Scope

- Story 008: the interactable that carries the prompt
- Story 011: the collect screen

---

## Files

- src/deliveries/deliveries.gd
- tests/integration/deliveries/deliveries_collect_test.gd
- tests/unit/deliveries/deliveries_collect_edge_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/deliveries/deliveries_collect_test.gd` — must exist and pass (AC-10 and AC-11 may sit in the unit file)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/deliveries-drop-box/story-003-step-2-payout.md`, `production/epics/deliveries-drop-box/story-004-step-3-delivery-and-refunds.md`
- Unlocks: `story-008-interactables.md`, `story-010-conservation-and-overnight-budget.md`
