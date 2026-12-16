# Story 010: Morning top-up and the overnight order

> **Epic**: Hunger, Munchies & Drunk
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hunger-munchies-drunk.md` (rules 14–17)
**Requirement**: `TR-hunger-munchies-drunk-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership (with ADR-0007 for the overnight order)
**ADR Decision Summary**: The overnight runs steps 1–4 in fixed order through slots modules register handlers in, then the wake-up save, then step 5; Hunger's charge and top-up are its slot handlers, so the saved section holds the charged values. The top-up calls Inventory's `top_up_home(player, food, floor)` for every Common-rarity food and never removes anything.
**ADR Version**: 2026-12-16 (ADR-0008); 2026-12-16 (ADR-0007)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW at MVP (nothing touches disk)
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Hunger registers its section and its overnight handlers in `setup`.
- Forbidden: Never call a module built later.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/hunger-munchies-drunk.md`, scoped to this story:*

- [ ] **AC-21:** a fridge holding 0 Sunflower Seeds, 1 Cheese Puffs, 10 Gummy Worms and a Pizza Rolls holds 2, 2, 10 and the Pizza Rolls after `day_started`, with nothing removed; a new record's fridge holds 2 of each Common food and the Cooler 2 Gas-Station Cheese Puffs; data with no Common-rarity food is refused at load, naming the rule.
- [ ] **AC-22:** in the overnight the order is the charge, the top-up, then the wake-up save, and the saved section holds the charged values.

---

## Implementation Notes

- A new record's two Cheese Puffs in the Cooler are a Hunger-owned `new_game` step calling Inventory (rule 16); a guest's new record gets the same.
- AC-22 waits on Save/Load's real wake-up save; run against the registry's in-memory snapshot (ADR-0008) and a fake Inventory until then.

---

## Out of Scope

- Story 009: the charge arithmetic
- Story 011: the section's shape and catch-up

---

## Files

- src/hunger/hunger.gd
- tests/integration/hunger/hunger_overnight_order_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/hunger/hunger_overnight_order_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hunger-munchies-drunk/story-009-overnight-charge.md`, `production/epics/day-night-sleep/story-007-overnight-handover.md`
- Unlocks: None
