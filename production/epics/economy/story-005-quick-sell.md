# Story 005: Quick Sell from the stringer

> **Epic**: Economy
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/economy.md` (rules 4, 7, 9; Edge Cases)
**Requirement**: `TR-economy-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: A Quick Sell changes shared state (a wallet and a stringer), so the request goes through `Session.request` and the host-side handler makes the calls: `remove_catch`, then `add_cash` with the quick price, then `fish_sold(player, entry)` for a fish and not for junk. `fish_sold` is a typed hub event carrying the player and the entry id.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Economy transactions are `GameCommand`s; `add_cash` is called only inside the host-side handler.
- Forbidden: Never call a shared-state command outside a host-side command handler.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/economy.md`, scoped to this story:*

- [ ] **AC-4:** a stringer catch with rarity 5 or 7 from test data, Quick Sold, is refused: the catch stays, and no cash or `fish_sold` changes.
- [ ] **AC-7:** with cash 0 and a stringer holding a Common (wf 0), two Legendaries of entry L (the player's `sold` for L is 1) and junk with a 5–25 band, Quick Selling all four in that order gives cash 100 + 2,400 + 1,600 + 15 = 4,115, four `remove_catch` calls, three `fish_sold` (none for the junk), and the Log's `sold` for L at 3.
- [ ] **AC-23:** a player at `cash_max` Quick Selling a Common stays at `cash_max`, with `remove_catch` called once and `fish_sold` sent once.

---

## Implementation Notes

- Order per catch is fixed: `remove_catch`, `add_cash`, `fish_sold`; the next catch reads the Log's `sold` after the previous `fish_sold`, which is what makes the second Legendary 1,600.
- Fakes for Inventory & Storage (`remove_catch`) and the Fishing Log (`sold` count, `fish_sold` listener) until those epics land; AC-7 reruns against the real neighbours when built.
- One confirm sells a selection: the command takes a list of stringer slots.

---

## Out of Scope

- Story 006: Appraise and the price display
- Story 010: the stand-in screen that sends the request

---

## Files

- src/economy/economy.gd
- tests/unit/economy/economy_quick_sell_refusal_test.gd
- tests/integration/economy/economy_quick_sell_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/economy/economy_quick_sell_test.gd` — must exist and pass (AC-4 and AC-23 may sit in the unit file)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/economy/story-001-wallet-add-cash-and-spend.md`, `production/epics/economy/story-003-full-and-quick-price.md`
- Unlocks: `story-010-stand-in-sell-screen.md`
