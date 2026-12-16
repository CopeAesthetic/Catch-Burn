# Story 008: Typed read-only records, states and refusals

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (States and Transitions; data rule 5)
**Requirement**: `TR-fish-database-spawn-tables-001`, `TR-fish-database-spawn-tables-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: After a clean check the parsed data becomes typed records (`Pond`, `FishEntry`, `JunkItem`), the raw Dictionaries are dropped, and lookups are typed `Dictionary[StringName, …]`. Record fields are properties over private members with a getter and a setter that reports an error; every Array and Dictionary in a record or lookup gets `make_read_only()` before Ready. `FishDB` is a `RefCounted` held by `Main`; `load_catalogue(world_path, knobs, report)` moves it Unloaded → Checking → Ready or Failed. `entry(id)` returns null for an unknown id.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version)
**Engine Notes**: To prove here (ADR-0004 point 3): whether a property with only a getter silently accepts an assignment (hence the reporting setter), and that `make_read_only()` makes an Array or Dictionary refuse writes. Both are NOT SOURCEABLE locally.

**Control Manifest Rules (this layer)**:
- Required: Record fields are read-only properties; every Array or Dictionary a record or lookup holds is made read-only before Ready. Saves, events and `CatchResult` carry ids, never records.
- Forbidden: Never add a content database to the tree.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/fish-database-spawn-tables.md` and ADR-0004, scoped to this story:*

- [ ] **AC-40:** in Unloaded, Checking or Failed, a catch request is refused with an error naming the state and no catch is returned.
- [ ] **AC-44:** a Ready database refuses a request for a pond not in the data, naming the pond, with no catch returned.
- [ ] **AC-6:** a species renamed in the data file only shows the new name in its record and in the catch result built from it.
- [ ] Assigning a record field reports an error and leaves the value unchanged; writing to a record's `tags` array or a lookup table fails (read-only proof recorded).

---

## Implementation Notes

- `roll` itself is story 010; here a stub `roll` checks state and pond first so AC-40 and AC-44 can run.
- AC-6's catch-result half completes when story 010 builds the result; the record half runs now.
- `ContentState` is shared with Gear DB and the strain catalogue.

---

## Out of Scope

- Story 010: the roll

---

## Files

- src/fish_db/fish_db.gd
- src/content/content_state.gd
- src/fish_db/pond.gd
- src/fish_db/fish_entry.gd
- src/fish_db/junk_item.gd
- tests/unit/fish_db/fish_db_records_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fish_db/fish_db_records_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-006-references-tags-areas-junk.md`
- Unlocks: `story-003-main-data-pass.md`, `story-009-mvp-content-and-fixture.md`, `story-010-catch-request-and-roll-budget.md` (in `production/epics/fish-database-spawn-tables/`)
