# Story 010: Conservation of cash and items; the 250 ms budget

> **Epic**: Deliveries & Drop Box
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/deliveries-drop-box.md` (Formulas, conservation rules; AC-20 starting value)
**Requirement**: `TR-deliveries-drop-box-004`, `TR-deliveries-drop-box-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions
**ADR Decision Summary**: The overnight's steps 1–4 run in Hold within a fixed time budget (Day, Night & Sleep AC-22: 3.3 s overnight, 1.5 s black hold). Neither ADR states Deliveries' share; the 250 ms here is a first-story acceptance criterion and a starting value to tune.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: Time with `Time.get_ticks_usec()` around the two handlers; a headless run is a floor for the real cost, so record the machine.

**Control Manifest Rules (this layer)**:
- Required: Performance tests specify a threshold and fail if exceeded.
- Forbidden: Never disable a failing check to pass CI.
- Guardrail: Deliveries' share of the overnight ≤ 250 ms with 200 catches and 50 order lines.

---

## Acceptance Criteria

*From GDD `design/gdd/deliveries-drop-box.md`, scoped to this story:*

- [ ] **AC-21:** over a scripted day of drops, take-backs, orders, cancels, one overnight and collects, after every call and for each player: wallet plus waiting cash plus the `paid` of pending lines and arrived items is unchanged by drops, take-backs, orders, cancels and step 3, rises at step 2 by exactly that player's payout total, falls at a collect by exactly the `paid` of the items delivered, and otherwise falls only by cash held back at `cash_max`; each dropped catch is in exactly one place, delivered `mg` equals ordered `mg`, and `seq` has risen strictly.
- [ ] **AC-20:** with 200 boxed catches and 50 order lines and fake neighbours that answer at once, steps 2 and 3 take no more than 250 ms of this system's share.

---

## Implementation Notes

- The scripted day is a fixed fixture, no random seeds; assert the invariant after every call, not only at the end.
- A check, not a unit test of a single call: AC-20 fails the run on breach and prints the measured time.
- Fake Economy returns fixed payouts at once, so the measured time is Deliveries' alone.

---

## Out of Scope

- Economy's pricing cost (Economy has no per-frame work)
- Day, Night & Sleep's overall 3.3 s check

---

## Files

- tests/unit/deliveries/deliveries_conservation_test.gd
- tests/integration/deliveries/deliveries_overnight_budget_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/deliveries/deliveries_conservation_test.gd` — must exist and pass
- Performance: `tests/integration/deliveries/deliveries_overnight_budget_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/deliveries-drop-box/story-003-step-2-payout.md`, `story-004-step-3-delivery-and-refunds.md`, `story-006-collect-all.md`, `story-007-shop-lines-and-per-player-isolation.md`, `story-009-save-section-and-size.md`
- Unlocks: Nothing
