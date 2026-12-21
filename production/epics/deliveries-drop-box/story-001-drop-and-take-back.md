# Story 001: Drop catches in the box and take them back

> **Epic**: Deliveries & Drop Box
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/deliveries-drop-box.md` (rules 1–3)
**Requirement**: `TR-deliveries-drop-box-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0003 for the command path)
**ADR Decision Summary**: The Drop Box is shared world state run by the host; a drop and a take-back are `GameCommand`s sent through `Session.request`, and the host-side handler changes the box. Every entry belongs to one player; a player acts only on their own.
**ADR Version**: 2026-12-14 (ADR-0002); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Changes to shared state (the Drop Box) are `GameCommand`s; the box is one world section keyed by player.
- Forbidden: Never call a shared-state command outside a host-side command handler.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/deliveries-drop-box.md`, scoped to this story:*

- [ ] **AC-1:** with a Common, a junk item and a Pumpkinseed on P's stringer, P dropping the Common and the junk in one confirm gives two `remove_catch` calls, a stringer holding only the Pumpkinseed, and two box catches with dropper P and `seq` 1 and 2 in that order; a later drop by Q is `seq` 3; when `remove_catch` fails for one selected catch, no record is made for it and the others are recorded.
- [ ] **AC-2:** P taking back a fresh appraised fish (`seq` 4) with a free stringer slot calls `return_catch`, leaves the stringer holding it with the same facts and appraised flag, and the box empty; with a full stringer the take-back is refused, the box is unchanged and the screen text is "Stringer full"; Q asking to take back P's catch is refused.
- [ ] **AC-3:** with three of P's catches in the box (`seq` 1, 2, 3) and two free slots, taking back the whole selection returns `seq` 1 and 2, leaves `seq` 3 in the box, and reports two returned.

---

## Implementation Notes

- Box record: catch facts (spoiled and appraised flags included), `dropper`, `seq`; `seq` is a per-save counter that rises by 1 and is never reused. A returned catch loses its `seq`.
- Selection order is the order given; drop one at a time through `remove_catch(player, slot)`, then record.
- Fakes for Inventory & Storage's `remove_catch` and `return_catch` until that epic lands (`return_catch` is owed to it by this GDD).

---

## Out of Scope

- Story 002: spoilage and the overnight
- Story 008: the interactable that opens the box
- Story 011: the drop-list screen

---

## Files

- src/deliveries/deliveries.gd
- src/deliveries/box_record.gd
- tests/unit/deliveries/deliveries_drop_take_back_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/deliveries/deliveries_drop_take_back_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None (test setup from `/test-setup`; fakes for Inventory & Storage)
- Unlocks: `story-002-overnight-spoilage-and-blackout.md`, `story-003-step-2-payout.md`, `story-006-collect-all.md`, `story-009-save-section-and-size.md`
