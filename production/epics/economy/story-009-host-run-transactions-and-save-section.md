# Story 009: Host-run transactions, save section and wiring

> **Epic**: Economy
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/economy.md` (rules 1, 15; Save/Load interaction)
**Requirement**: `TR-economy-004`, `TR-economy-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0008 for the section)
**ADR Decision Summary**: A change to shared state goes through `Session.request`, and the host runs one request at a time and tells guests the result. Economy registers a `economy` player section in its own `setup` from the 2 KB shared player share: plain values (`{"cash": int}`), a version from 1, bound-method Callables, `new_game` giving 0.
**ADR Version**: 2026-12-14 (ADR-0002); 2026-12-16 (ADR-0008)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Section Callables are bound methods, never lambdas (ADR-0008). Co-op transport is ADR-0015's; the host path is tested with two local players and fakes.

**Control Manifest Rules (this layer)**:
- Required: Economy registers its save section in `setup` from the 2 KB share; shared-state changes are `GameCommand`s.
- Forbidden: Never register a lambda; never write another module's section.
- Guardrail: Save sections stay within `budget_bytes`.

---

## Acceptance Criteria

*From GDD `design/gdd/economy.md`, scoped to this story:*

- [ ] **AC-16:** players A and B with 1,000 each both spending 800 in the same frame end at 200 each; then A spending 300 returns false and B's cash is unchanged.
- [ ] **AC-17:** a host with 12,345 and a guest with 67, saved and loaded through the registry, both have exactly 12,345 and 67.

---

## Implementation Notes

- Every wallet-changing path (Quick Sell, Appraise, orders, Deliveries' collect) arrives as a `GameCommand`; wire the handlers in `setup` and keep the pure methods (stories 001, 005–008) callable by tests.
- Section name `economy`, scope player, `budget_bytes` from the 2 KB share (ADR-0008 point 6); a loaded negative or over-`cash_max` value is clamped and logged, never trusted.
- Registers with `Main`'s build at the Feature step; Economy is built before Deliveries and never calls it.

---

## Out of Scope

- Network replication of the result to guests (Multiplayer, Alpha; ADR-0015)
- Deliveries' own section (Deliveries story 009)

---

## Files

- src/economy/economy.gd
- tests/integration/economy/economy_host_transactions_test.gd
- tests/integration/economy/economy_save_section_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/economy/economy_host_transactions_test.gd` and `economy_save_section_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/economy/story-001-wallet-add-cash-and-spend.md`; the `save-load` epic's `story-001-section-registration.md` and the `session-composition` epic's request path
- Unlocks: Deliveries & Drop Box `story-009-save-section-and-size.md`
