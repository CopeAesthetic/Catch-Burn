# Story 003: Keep-rank ties, spoiled fish and junk

> **Epic**: Inventory & Storage
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/inventory-storage.md` (rule 4, Formula 2)
**Requirement**: `TR-inventory-storage-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `catch_kept` and `catch_let_go(player, caught, reason)` are announced by Inventory only, through the hub wrappers, with `reason` from the closed list `&"stringer_full"`, `&"bumped"`. Dispatch is synchronous and in build order.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Emitters use the hub's `announce_*` wrapper, never `emit` directly.
- Forbidden: Never modify a `CatchResult`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/inventory-storage.md`, scoped to this story:*

- [ ] **AC-6:** a full stringer of five spoiled Legendaries of equal rank, landing a fresh Common: the earliest landed one (front of the list) is let go (`bumped`) and the Common kept. With four spoiled Commons and a spoiled Legendary that is the earliest landed, landing a fresh Common lets go the spoiled Common with the lowest weight fraction, and the Legendary stays on the stringer.
- [ ] **AC-7:** junk landed on a full stringer of fresh fish is let go (`stringer_full`); a fish landed on a full stringer of junk lets go the earliest landed junk (`bumped`); spoilage (rule 11) never marks junk spoiled.

---

## Implementation Notes

*Derived from GDD rule 4 and Formula 2:*

- Spoiled ranks below fresh, so a spoiled Legendary is the first to go among equals only after spoiled lower rarities; follow Formula 2's order exactly and test the two AC-6 cases as separate fixtures.
- Junk takes a slot like a fish and ranks below every fish; among equal ranks the earliest landed (list front) is the one let go.
- The "junk never spoils" assertion calls story 009's spoilage function with a fake; this story only fixes the rank and the let-go reasons.

---

## Out of Scope

- Story 002: the basic bump and the strict-outrank boundary
- Story 009: spoilage at overnight step 1

---

## Files

- src/inventory_storage/keep_rank.gd
- src/inventory_storage/inventory_storage.gd
- tests/unit/inventory_storage/inventory_storage_keep_rank_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/inventory_storage/inventory_storage_keep_rank_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/inventory-storage/story-002-landing-and-keep-the-best.md`
- Unlocks: `story-009-overnight-spoilage-and-guest-catch-up.md` (in `production/epics/inventory-storage/`)
