# Story 009: Overnight spoilage and the frozen-guest catch-up

> **Epic**: Inventory & Storage
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/inventory-storage.md` (rule 11)
**Requirement**: `TR-inventory-storage-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership (with ADR-0003 for the overnight slot)
**ADR Decision Summary**: Inventory registers the `inventory` player section with a `catch_up(player)` at `catch_up_step` 1 (spoil the stringer). When a guest record is restored and the save's `day_number` exceeds its `left_day`, the registry runs every registered `catch_up` once, ordered by step then registration, after that record's `from_plain`s and before the player is placed; it raises no `day_started`. Overnight steps 1–3 are handlers registered with Day, Night & Sleep's `register_overnight_step(slot, handler)`, run in slot order.
**ADR Version**: 2026-12-16 (ADR-0008); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW at MVP (nothing touches disk)
**Engine Notes**: ADR-0008 builds and tests the catch-up on a synthetic guest record at MVP; joins are ADR-0015's.

**Control Manifest Rules (this layer)**:
- Required: Inventory registers its section in `setup` (8 KB, step 1 catch-up). Overnight step handlers are registered in `setup`.
- Forbidden: Never write another module's section; never leave a line, wait or catch alive into steps 1–4.
- Guardrail: `inventory` section ≤ 8 KB (story 011).

---

## Acceptance Criteria

*From GDD `design/gdd/inventory-storage.md`, scoped to this story:*

- [ ] **AC-16:** with one fresh fish and one junk on the stringer, a strain stack and a food in the Cooler, and Day, Night & Sleep's overnight with fakes for payout and deliveries that log their calls, the overnight leaves the fish spoiled, the junk and the Cooler unchanged, and the log shows spoilage finished before payout began. *Pairs with Day, Night & Sleep AC-12 and AC-13.*
- [ ] **AC-27:** with a host in the session holding 1 fresh fish and an absent guest record holding 2 fresh fish and 1 junk, spoilage at step 1 spoils the host's fish and leaves the guest's catches unchanged; restoring that guest's record with a catch-up (Save/Load rule 14) then spoils both fish and not the junk.

---

## Implementation Notes

- Register the spoilage handler with `register_overnight_step(1, handler)` as a bound method; it marks every fish on the stringer of each player in `Session.players()` as spoiled and touches nothing else (junk, Cooler, dresser, fridge). A spoiled fish keeps its slot and sells at the Quick Sell price (Economy's rule).
- The catch-up runs the same function for one player; it is registered through the section's `catch_up` / `catch_up_step = 1` fields (story 011 owns the registration, this story supplies the Callable).
- Only The Drop Box keeps a fish fresh; no Cooler or stringer step does.

---

## Out of Scope

- Story 011: the section registration itself
- Deliveries & Drop Box and Economy epics: the payout step (faked here)
- ADR-0015: joins and real guests

---

## Files

- src/inventory_storage/inventory_storage.gd
- tests/integration/inventory_storage/inventory_storage_spoilage_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/inventory_storage/inventory_storage_spoilage_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/inventory-storage/story-003-keep-rank-ties-spoiled-and-junk.md`; `production/epics/day-night-sleep/story-007-overnight-handover.md`; `production/epics/save-load/story-005-catch-up-for-frozen-guests.md`
- Unlocks: `story-011-player-section-round-trip.md` (in `production/epics/inventory-storage/`)
