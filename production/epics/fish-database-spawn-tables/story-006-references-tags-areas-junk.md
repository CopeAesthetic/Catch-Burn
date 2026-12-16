# Story 006: References, tags, areas and junk checks

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (data rules 7, 9, 10 and 11)
**Requirement**: `TR-fish-database-spawn-tables-001`, `TR-fish-database-spawn-tables-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Ids are snake_case strings, unique within their catalogue, converted to `StringName` at load, never changed or reused. Cross-references are by id (an entry's `pond`, a pond's `area`, a species' `tags`), and each is checked to exist. `world.json` holds the areas, the closed lure-family tag list and the shared junk pool.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version); APIs LOW
**Engine Notes**: Parsed keys are `String`; lookups into parsed data use `String(name)`.

**Control Manifest Rules (this layer)**:
- Required: Each database's checks are a pure function with one failing fixture per rule. Ids are snake_case, converted to `StringName`.
- Forbidden: Never rename or reuse an id.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/fish-database-spawn-tables.md`, scoped to this story:*

- [ ] **AC-5:** an empty shared junk list fails.
- [ ] **AC-39:** a species with no tag, or with a tag not on the tag list, fails, naming the species and (for an unlisted tag) the tag.
- [ ] **AC-42:** a pond naming an area not on the area list (or none), or a regional junk item doing so, fails, naming the pond or item and the area.
- [ ] **AC-48:** a pond entry naming a species not on the species list, or a pond not on the pond list, or a one-off Lost Legend with no name, fails, naming the entry and the missing reference; a one-off Lost Legend with no tag loads.

---

## Implementation Notes

- A one-off Lost Legend (Champ, El Rey Sábalo) carries its own name, weight range, art and note and is not a species; a real-species Lost Legend (the Silver Trout) points to its species.
- Duplicate ids within a catalogue fail too (ADR-0004 point 2).

---

## Out of Scope

- Gear & Item Database epic: checking lure tags against this tag list

---

## Files

- src/fish_db/fish_db_check.gd
- tests/unit/fish_db/fish_db_reference_checks_test.gd
- tests/fixtures/data/fish_db/

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fish_db/fish_db_reference_checks_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-005-pond-structure-checks.md`
- Unlocks: `production/epics/fish-database-spawn-tables/story-008-records-states-and-refusals.md`
