# Story 006: Cooler stacks, caps and the room for a move

> **Epic**: Inventory & Storage
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/inventory-storage.md` (rules 5, 6; Formulas 3, 4)
**Requirement**: `TR-inventory-storage-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Tuning knobs live in `data/tuning/<system>.json`, checked at step 3 by the system's `knob_schema()` (name, type, range from the GDD's Tuning Knobs table, failure policy `refuse`) and handed to `setup()`. Gameplay values (`flower_cap_mg`, `conc_cap_mg`, `food_cap`, `gram_step_mg`) are never hardcoded.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Use whole-milligram `int`s throughout; never a `float` amount.

**Control Manifest Rules (this layer)**:
- Required: Tuning values come from `data/tuning/<system>.json` via `knobs` in `setup()`.
- Forbidden: Never hardcode a cap or step.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/inventory-storage.md`, scoped to this story:*

- [ ] **AC-9:** an empty Lunchbox with the starting caps, adding 20,000 mg of one strain's flower gives three stacks of 7,000, 7,000 and 6,000 mg; adding 1,000 mg of the same strain's concentrate takes the fourth slot as a separate stack; beer moved toward the Cooler is refused and nothing changes.
- [ ] **AC-10:** with a Lunchbox holding 5,000 mg of Reggie flower in one slot, 3 Gummy Worms in another and two empty slots, and a dresser with 30,000 mg of Reggie flower, moving 20,000 mg in moves 16,000 mg (the dresser keeps 14,000 mg; the Cooler holds 7,000, 7,000, 7,000). With no room for the kind, 0 moves, the menu text is "No room in the Cooler" and both sides are unchanged. With one Reggie flower stack of 8,000 mg over a lowered cap of 7,000, 3 Gummy Worms and two empty slots, moving 30,000 mg moves 14,000 mg (never a negative amount), leaves the 8,000 mg stack unchanged, and the two new stacks hold 7,000 mg each.

---

## Implementation Notes

*Derived from GDD rules 5–6 and Formulas 3–4:*

- A kind is one strain in one form, or one food; flower and concentrate of a strain are two kinds. Adding fills the fullest non-full stack first, so a kind never holds more than one part-full stack after an add.
- Formula 4: `room` is computed from free capacity in non-full stacks plus empty slots times the cap, clamped at 0; the move is `min(request, source, room)`. A move that does not fit moves what fits and says so. No remainder is stranded: the menu step is `gram_step_mg` plus an "All" option.
- Beer never enters the Cooler. Moves go both ways (home to Cooler and back); the UI is story 013/015's, this story is the model.

---

## Out of Scope

- Story 007: the load check against Chill Meter's grams per hit
- Story 008: using things up
- Story 013: the menu state; story 015: the screens

---

## Files

- src/inventory_storage/cooler.gd
- src/inventory_storage/inventory_storage.gd
- tests/unit/inventory_storage/inventory_storage_cooler_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/inventory_storage/inventory_storage_cooler_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/inventory-storage/story-001-containers-and-starting-kit.md`, `story-005-loadout-capacities-and-equipping.md`; `production/epics/fish-database-spawn-tables/story-002-knob-schema.md`
- Unlocks: `story-007-stack-cap-load-check.md`, `story-008-using-things-up.md`, `story-012-load-repair.md`, `story-013-dock-menu-state-and-clock.md` (in `production/epics/inventory-storage/`)
