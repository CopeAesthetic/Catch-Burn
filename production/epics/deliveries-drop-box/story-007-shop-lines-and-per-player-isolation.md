# Story 007: Gear and food lines; each player sees only their own

> **Epic**: Deliveries & Drop Box
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/deliveries-drop-box.md` (rules 12, 13, 16)
**Requirement**: `TR-deliveries-drop-box-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0003)
**ADR Decision Summary**: The host runs every drop, take-back, order, cancel and collect and tells guests the result; the box's records are keyed by player and each player acts only on their own. The host handles one request at a time.
**ADR Version**: 2026-12-14 (ADR-0002); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None. Co-op transport is ADR-0015's; this story tests two local player slots with fakes.

**Control Manifest Rules (this layer)**:
- Required: Changes to shared state are `GameCommand`s run by the host; records are keyed by player.
- Forbidden: Never let one player act on another's records.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/deliveries-drop-box.md`, scoped to this story:*

- [ ] **AC-14:** with a fake Shop placing a gear line and a food line for P (provisional until Shop (Jane) is designed), the overnight and P's collect send the gear to `add_gear` and the food to `add_home`, and Q sees neither.
- [ ] **AC-15:** with P and Q each holding a waiting payout, an arrival and an order line, P's view lists only P's; P asking to cancel Q's line is refused by the host; both collecting in the same frame changes each wallet and store only by that player's own totals.

---

## Implementation Notes

- The line shape for Jane is `{kind, id, amount, paid}`, the same life as a strain line: placed with `paid`, cancellable, delivered at step 3, collected through story 006.
- `view(player)` is the one read path for screens; it takes the requester and never accepts another player's id as an argument the caller controls.
- The Shop (Jane) epic is Alpha and not designed; keep the fake's call shape minimal and mark it provisional in the test.

---

## Out of Scope

- Shop (Jane) epic: stock, the sale, the screen
- Multiplayer (Alpha; ADR-0015): replication and rejoin

---

## Files

- src/deliveries/deliveries.gd
- tests/integration/deliveries/deliveries_shop_lines_test.gd
- tests/integration/deliveries/deliveries_per_player_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/deliveries/deliveries_shop_lines_test.gd` and `deliveries_per_player_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/deliveries-drop-box/story-005-orders-and-cancel.md`, `production/epics/deliveries-drop-box/story-006-collect-all.md`
- Unlocks: `story-010-conservation-and-overnight-budget.md`
