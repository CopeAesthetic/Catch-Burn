# Story 005: Starter data and data-only renames

> **Epic**: Gear & Item Database
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/gear-item-database.md` (Core Rules "Equipping and owning"; Formulas 2 and 3)
**Requirement**: `TR-gear-item-database-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: The MVP ships `gear.json` and `data/tuning/gear_db.json`. Display names are data (`"name"`); ids are what saves and events carry. Nothing is written in code. The draft content document is converted to `data/content/` by a tools script.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version; no engine-reference file covers `JSON` or `FileAccess` reading)
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: All content is JSON under `res://data/`; ordered content is a JSON array. Display names are data.
- Forbidden: Never write an item, modifier or amount in code.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/gear-item-database.md`, scoped to this story:*

- [ ] **AC-16:** on a new game the starting loadout holds Grandpa's Cane Pole and the One Hitter equipped, the line, lure and mask slots empty, and the Lunchbox (4 stash slots), Rope Stringer (5) and Rental Kayak in use.
- [ ] **AC-8:** with one shipped item renamed in the data file only, that item's record carries the new name and no source file changes.
- [ ] The shipped starter `gear.json` and `gear_db.json` pass `check` and reach Ready, carrying the ladders of Formula 3 and the smoking items of Formula 2 that have numbers (Open Question 2 items wait for story 014).

---

## Implementation Notes

- Only items with numbers ship now: starting kit, the three ladders (Formula 3), the smoking table (Formula 2), the Gas Mask and the beer and Common foods (Hunger's food table).
- The starting loadout is read from the data's starting kit; Inventory consumes it (its own epic).
- Rental Kayak adds 0 to `paddle_speed` and `tip_resistance`; the Controller owns the bases.

---

## Out of Scope

- Story 014: the full catalogue (AC-1, Blocked on Open Question 2)
- Inventory & Storage epic: who holds the loadout

---

## Files

- data/content/gear.json
- data/tuning/gear_db.json
- tests/unit/gear_db/gear_db_starter_data_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/gear_db/gear_db_starter_data_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/gear-item-database/story-004-load-states-order-and-refused-calls.md`, `production/epics/fish-database-spawn-tables/story-009-mvp-content-and-fixture.md`
- Unlocks: `story-013-main-step-3-wiring.md`, `story-014-full-catalogue-loads.md`
