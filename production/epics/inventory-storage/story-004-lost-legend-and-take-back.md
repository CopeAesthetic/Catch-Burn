# Story 004: Lost Legend release and Drop Box take-back

> **Epic**: Inventory & Storage
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/inventory-storage.md` (rules 3, 13)
**Requirement**: `TR-inventory-storage-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `fish_landed` carries a `CatchResult` (plain values, read-only) whose `is_lost_legend` flag is set by the Fish Database. Inventory announces `catch_kept` / `catch_let_go` only for catches it handles; a module never calls a module built after it, so Deliveries reaches Inventory through direct calls to a module built earlier.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Direct calls go only to modules built earlier; later modules reach this one by calling it.
- Forbidden: Never call a module built later.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/inventory-storage.md` and rule 13, scoped to this story:*

- [ ] **AC-8:** with a stringer with free slots and a Fishing Log fake, a Lost Legend landed leaves the stringer unchanged, emits no `catch_kept`, and the fake records the landing. *Reel-in Needle and Lost Legends are fakes until those epics land.*
- [ ] *(rule 13)* `remove_catch(player, catch)` takes a catch off the stringer; `return_catch(player, catch)` puts one back in a free slot, and with a full stringer returns false and changes nothing (keep-the-best never bumps on a take-back, and no event is emitted).

---

## Implementation Notes

- A Lost Legend is photographed and released: it takes no slot and keep-the-best never sees it (rule 3). The check is on `is_lost_legend`, before any ranking.
- `remove_catch` / `return_catch` are Deliveries & Drop Box's calls (its rule 8); build and test them here with a fake caller.

---

## Out of Scope

- Story 002: the normal landing path
- Deliveries & Drop Box epic: the box itself

---

## Files

- src/inventory_storage/inventory_storage.gd
- tests/integration/inventory_storage/inventory_storage_lost_legend_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/inventory_storage/inventory_storage_lost_legend_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/inventory-storage/story-002-landing-and-keep-the-best.md`
- Unlocks: None
