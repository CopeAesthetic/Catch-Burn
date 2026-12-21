# Story 010: Retired items are inert

> **Epic**: Gear & Item Database
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/gear-item-database.md` (Edge Cases; data catalogue)
**Requirement**: `TR-gear-item-database-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: A removed item stays in the data with `"retired": true` and loads as an inert item: it adds no stat and sells for nothing. A save naming a retired id loads it as inert; a save naming an id the data does not know is ignored and reported in the log. Neither stops the game.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Ids are never renamed or reused; a removed item stays with `"retired": true`.
- Forbidden: Never fail the start for a retired or unknown id read from a save.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/gear-item-database.md`, scoped to this story:*

- [ ] **AC-32:** given a save holding an id the data marks retired, loading starts the game and the item is held as an inert item with no stat change.
- [ ] A retired item's modifiers are excluded from `resolve` even when it sits in the loadout, and its record still answers `is_retired` with its name and kind.
- [ ] An id the data does not know at all is ignored and logged, and no error stops the game.

---

## Implementation Notes

- The save section that holds the ids is Inventory's (ADR-0008); this story proves the Gear side with a loadout built from ids.
- A retired record keeps its id so the duplicate-id check (story 001) still applies to it.

---

## Out of Scope

- Inventory & Storage: the save section and its load order
- Economy: retired items sell for nothing

---

## Files

- src/gear_db/gear_db.gd
- tests/unit/gear_db/gear_db_retired_items_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/gear_db/gear_db_retired_items_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/gear-item-database/story-006-percent-stacking-and-bands.md`
- Unlocks: None
