# Story 004: Load states, load order and refused calls

> **Epic**: Gear & Item Database
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/gear-item-database.md` (States and Transitions; "How a gameplay system gets a value")
**Requirement**: `TR-gear-item-database-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: `GearDB` is a pure `RefCounted` held by `Main`. It loads only after Fish DB is Ready (the data rule on lure tags needs the tag list). After a clean check the parsed data becomes typed read-only records (a getter and an erroring setter, arrays and dictionaries made read-only) and the raw Dictionaries are dropped. States are Unloaded, Checking, Ready, Failed.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version; no engine-reference file covers `JSON` or `FileAccess` reading)
**Engine Notes**: ADR-0004 asks each content class name to be checked with `ClassDB.class_exists` (`GearItem`, `StatKey`) against 4.7; record the result in the test.

**Control Manifest Rules (this layer)**:
- Required: After a clean check, data becomes typed read-only records; saves, events and results carry ids, never records.
- Forbidden: Never read a file under `res://data/` after boot.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/gear-item-database.md`, scoped to this story:*

- [ ] **AC-34:** with the fixture Fish Database held in Unloaded, telling this database to load leaves it Unloaded and checks nothing, and a `resolve` call is refused with an error naming the state; when the fixture reaches Ready, this database moves to Checking.
- [ ] **AC-36:** with the database Ready, `resolve` with the stat key `luck` is refused with an error naming the key and returns no value.
- [ ] Assigning a record field reports an error and leaves the value unchanged; a failed check leaves the state Failed and the report names the rule (read-only proof recorded).

---

## Implementation Notes

- Failed ends only by fixing data and restarting; there is no retry path.
- `resolve` here is a stub that checks state and key first; story 006 onward builds the value.
- No `GearItem` record carries a price (Economy's).

---

## Out of Scope

- Stories 006–008: the resolved values
- Story 013: Main's step 3 pass

---

## Files

- src/gear_db/gear_db.gd
- src/gear_db/gear_item.gd
- src/gear_db/stat_key.gd
- src/content/content_state.gd
- tests/unit/gear_db/gear_db_states_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/gear_db/gear_db_states_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/gear-item-database/story-002-stat-keys-modifier-kinds-and-amounts.md`, `story-003-lure-tags-knobs-and-food-amounts.md`, `production/epics/fish-database-spawn-tables/story-008-records-states-and-refusals.md`
- Unlocks: `story-005-starter-data-and-renames.md`, `story-006-percent-stacking-and-bands.md`, `story-013-main-step-3-wiring.md`
