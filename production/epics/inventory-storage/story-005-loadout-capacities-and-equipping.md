# Story 005: Loadout, capacities and equipping

> **Epic**: Inventory & Storage
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/inventory-storage.md` (rules 8, 9; Formula 1)
**Requirement**: `TR-inventory-storage-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format (with ADR-0006 for `set_kayak`)
**ADR Decision Summary**: Gear's `resolve(stat_key, base, loadout)` turns a base and a `Loadout` into a value; the data is loaded and validated once at step 3 and a failed content rule stops the game, naming every broken value. Inventory calls `set_kayak(player, kayak_id)` when the kayak changes and once at `new_game()` / restore; Player Controller resolves stats through `GearDB.resolve`.
**ADR Version**: 2026-12-14 (ADR-0004); 2026-12-16 (ADR-0006)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: ADR-0004 leaves open who supplies `loadout(player)` and when; this story fixes it: Inventory, on demand, never cached across an equip.

**Control Manifest Rules (this layer)**:
- Required: Inventory calls `set_kayak(player, kayak_id)` when the kayak changes and once at `new_game()`/restore. Content is read through data, never hardcoded.
- Forbidden: Never hardcode a capacity or a ladder step in code.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/inventory-storage.md`, scoped to this story:*

- [ ] **AC-13:** a player who does not own the Glass Pipe cannot equip it (refused); emptying the rod slot is refused and the rod stays; an owned lure chosen again from the owned list is in exactly one slot.
- [ ] **AC-14:** a player owning the Rope and Chain Stringers and the Lunchbox has a stringer capacity of 8 and a Cooler capacity of 4, and `loadout` holds the Chain Stringer, not the Rope; the starting kit alone gives 5 and 4; data whose starter stringer step has a flat of 0 fails the data check at load, naming the ladder.

---

## Implementation Notes

*Derived from GDD rules 8–9, Formula 1 and ADR-0004:*

- `loadout(player)` returns the five Tackle Box slots plus the best owned step of each ladder (Cooler, stringer, kayak). Capacities are `resolve(stringer_slots, 0, loadout)` and `resolve(stash_slots, 0, loadout)` (base 0, so the step's amount is the total).
- A change takes effect at once; only owned items equip, each in its own slot and in one slot at a time; the rod slot swaps but never empties.
- The ladder data check belongs to the Gear DB's load; this story asserts the failure is reachable through Inventory's own knob/data use, with the ladder named.
- Call `set_kayak` on a kayak step change and at `new_game()` (a fake Player Controller records the call).

---

## Out of Scope

- Story 006: how capacity limits stacks
- Gear & Item Database epic: the ladders and `resolve` themselves (fakes until they land)

---

## Files

- src/inventory_storage/inventory_storage.gd
- src/inventory_storage/loadout_builder.gd
- tests/unit/inventory_storage/inventory_storage_loadout_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/inventory_storage/inventory_storage_loadout_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/inventory-storage/story-001-containers-and-starting-kit.md`; the Gear & Item Database epic for `resolve` and the ladders (stories not yet created: use a fake until they land)
- Unlocks: `story-006-cooler-stacks-and-room.md`, `story-013-dock-menu-state-and-clock.md` (in `production/epics/inventory-storage/`)
