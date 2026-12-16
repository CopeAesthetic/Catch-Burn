# Story 010: Blackout clear and the home stores

> **Epic**: Inventory & Storage
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/inventory-storage.md` (rules 12, 13)
**Requirement**: `TR-inventory-storage-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Hunger (built after Inventory) calls `blackout_clear(player)` directly; Deliveries calls `add_home` and `add_gear` directly. Direct calls go only to modules built earlier, so these are Inventory's public methods, not events. Per-player private state changes stay inside the owning module.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Later modules call earlier ones; each public method is unit-testable by injection.
- Forbidden: Never call a module built later.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/inventory-storage.md`, scoped to this story:*

- [ ] **AC-17:** with 3 catches on the stringer, 2 Cooler stacks, strains in the dresser, food and beer in the fridge and a full Tackle Box, `blackout_clear` empties the stringer and the Cooler and leaves everything else unchanged.
- [ ] **AC-18:** `add_home` adds a strain's flower to the dresser and a food and a beer to the fridge; with the MVP greybox shack (no dresser object), the Stash view still lists the dresser's strains.

---

## Implementation Notes

*Derived from GDD rules 12–13:*

- `add_home(player, kind, amount)`: strains to the dresser (one stack per strain and form, whole milligrams), food and beer to the fridge; `add_gear(player, id)` adds to gear owned, owning twice changes nothing (story 001).
- The dresser and fridge exist as data even with no scene object; the Stash view reads them directly through a plain function (`stash_view(player)`) so the model is testable without UI.
- `blackout_clear` raises no event; Hunger announces `blacked_out`.

---

## Out of Scope

- Story 013: opening Stash
- Story 015: the Stash screen
- Deliveries & Drop Box and Hunger epics: the callers

---

## Files

- src/inventory_storage/inventory_storage.gd
- tests/unit/inventory_storage/inventory_storage_home_stores_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/inventory_storage/inventory_storage_home_stores_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/inventory-storage/story-001-containers-and-starting-kit.md`, `story-006-cooler-stacks-and-room.md`
- Unlocks: `story-013-dock-menu-state-and-clock.md` (in `production/epics/inventory-storage/`)
