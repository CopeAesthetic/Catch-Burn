# Story 001: Per-player containers and the New Sesh starting kit

> **Epic**: Inventory & Storage
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/inventory-storage.md` (rules 1, 10; Formula 1)
**Requirement**: `TR-inventory-storage-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: Players are `int` slots (0 is the host and, at MVP, the only player). Per-player state is a `Dictionary` keyed by slot, or a per-slot object, inside the owning module; a module never stores "the player" as one value. Every per-player method, event and saved record carries the slot.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Since 4.7 an override of a typed method inherits its return type: test fakes of `Session` need an explicit `return`.

**Control Manifest Rules (this layer)**:
- Required: Each module keeps per-player state keyed by the `int` slot. Inventory registers its save section in `setup` (story 011).
- Forbidden: Never store "the player" as a single value; never hold a reference to a module built later.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/inventory-storage.md`, scoped to this story:*

- [ ] **AC-1:** with two players A and B, each with an empty Rope Stringer, a fish landed on A's line leaves A's stringer holding 1 catch and B's stringer, Cooler, Tackle Box, gear owned, dresser and fridge unchanged.
- [ ] **AC-15:** at New Sesh the five starting-kit items are owned, Grandpa's Cane Pole and the One Hitter are equipped, the line, lure and mask slots are empty, the stringer and dresser are empty, the Cooler holds exactly 2 Gas-Station Cheese Puffs, and the fridge holds Hunger's morning top-up of 2 of each Common food (faked here). `add_gear` of an item already owned leaves gear owned unchanged.

---

## Implementation Notes

- Six containers per player: stringer (ordered list, oldest landing first), Cooler (stacks), Tackle Box (five slots), gear owned, dresser, fridge. A new record per slot comes from `new_game(player)` (story 011 registers it).
- The starting kit and its ids come from the Gear & Item Database's data (ADR-0004); until that epic's stories land, a fake `GearDB` supplies it.
- The fridge top-up is Hunger's (`top_up_home`, story 008); assert it through a fake, not by building Hunger.
- Landing a fish (the listener) is story 002; this story provides the per-slot record and the "A changes, B does not" isolation.

---

## Out of Scope

- Story 002: the `fish_landed` listener and keep-the-best
- Story 005: capacities and `loadout`
- Story 011: the save section

---

## Files

- src/inventory_storage/inventory_storage.gd
- src/inventory_storage/player_inventory.gd
- tests/unit/inventory_storage/inventory_storage_containers_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/inventory_storage/inventory_storage_containers_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/session-composition/story-001-session-players-and-stream-seeds.md`; the Gear & Item Database epic for the starting kit (stories not yet created: use a fake until they land)
- Unlocks: `story-002-landing-and-keep-the-best.md`, `story-005-loadout-capacities-and-equipping.md`, `story-006-cooler-stacks-and-room.md` (in `production/epics/inventory-storage/`)
