# Story 008: Using things up: `take_mg`, `take_food`

> **Epic**: Inventory & Storage
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/inventory-storage.md` (rule 7)
**Requirement**: `TR-inventory-storage-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `take_mg`, `take_food` and `wake_in_bed` are direct commands that change per-player private state, so they stay direct calls to a module built earlier (Chill and Hunger are built after Inventory). A command that changes shared state would be a `GameCommand`; these do not. At Alpha, Inventory Open Question 12 may make them host-applied (ADR-0015).
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Use whole-number milligrams; an amount of 0 or less is an error, not a no-op.

**Control Manifest Rules (this layer)**:
- Required: Direct calls go only to modules built earlier; later modules (Chill, Hunger) call these.
- Forbidden: Never decide whether the player may smoke or eat: Chill and Hunger decide.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/inventory-storage.md`, scoped to this story:*

- [ ] **AC-11:** with two stacks of one strain and form, 7,000 mg and 1,250 mg, `take_mg` asking 1,500 mg returns 1,500, the 1,250 mg stack is gone with its slot free, and the other holds 6,750 mg; with none of that kind it returns 0; asking 0 or a negative amount is refused with an error and nothing changes.
- [ ] **AC-12:** `take_food(player, Honey Bun, fridge)` with no Honey Bun in the fridge returns 0; `take_food(player, Honey Bun, Cooler)` with 2 in the Cooler returns 1 and 1 remains.

---

## Implementation Notes

*Derived from GDD rule 7:*

- `take_mg(player, strain, form, mg)` removes as much as held up to the amount asked, smallest stack first as AC-11 shows, and returns what it removed. A stack at 0 frees its slot.
- `take_food(player, food, source)` takes one, naming the source (Cooler on the water; Cooler or fridge at home); beer goes the same way from the fridge.
- Also provide `first_food(player)` (first food kind in Cooler slot order, or none) and `top_up_home(player, food, floor)` (adds only what is missing up to `floor`, returns the amount added, never removes). Hunger calls both; cover them with one derived test each.

---

## Out of Scope

- Chill Meter & Smoking and Hunger epics: whether the player may smoke or eat, and what a short amount means

---

## Files

- src/inventory_storage/inventory_storage.gd
- tests/unit/inventory_storage/inventory_storage_use_up_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/inventory_storage/inventory_storage_use_up_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/inventory-storage/story-006-cooler-stacks-and-room.md`
- Unlocks: None
