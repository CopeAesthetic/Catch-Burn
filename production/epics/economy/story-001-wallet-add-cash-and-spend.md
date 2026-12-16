# Story 001: Wallet, add_cash and spend

> **Epic**: Economy
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/economy.md` (rules 1, 2)
**Requirement**: `TR-economy-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (with ADR-0002 for the host-side rule)
**ADR Decision Summary**: One wallet per player in whole cents. `add_cash` and `spend` are the only two money calls; every change announces `cash_changed(player, cash, delta, reason)` through the hub. `add_cash` is a shared-state change: called only inside a host-side command or overnight-step handler, never directly by a requester.
**ADR Version**: 2026-12-14 (ADR-0003); 2026-12-14 (ADR-0002)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Changes to shared state (Economy transactions) are `GameCommand`s; the pure wallet logic stays callable from the host-side handler.
- Forbidden: Never call a shared-state command (for example `add_cash`) outside a host-side command or overnight-step handler.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/economy.md`, scoped to this story:*

- [ ] **AC-1:** a new player record has cash 0; after every call of a fixed `add_cash` / `spend` sequence that tries to go below 0 and above `cash_max`, cash is between 0 and `cash_max`.
- [ ] **AC-2:** with cash 1,000, `spend(p, 1500)` returns false, leaves cash 1,000 and emits no `cash_changed`; `spend(p, 1000)` returns true, leaves cash 0 and emits exactly one `cash_changed(p, 0, −1000, reason)`; with cash `cash_max` − 100, `add_cash(p, 500)` leaves cash at `cash_max`.

---

## Implementation Notes

- `cash_max` comes from the tuning file (story 002); until it lands, inject it through a test fixture.
- A clamped `add_cash` reports the delta actually applied, not the amount asked.
- Per-player wallet array keyed by slot; a guest's first join starts at 0 (rule 1).

---

## Out of Scope

- Story 002: the `cash_max` data and its load checks
- Story 009: the save section and `GameCommand` routing

---

## Files

- src/economy/economy.gd
- tests/unit/economy/economy_wallet_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/economy/economy_wallet_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None (test setup from `/test-setup`; the hub's `cash_changed` signal from the `event-hub` epic)
- Unlocks: `story-005-quick-sell.md`, `story-006-appraise-and-spoiled-display.md`, `story-007-strain-orders.md`, `story-009-host-run-transactions-and-save-section.md`
