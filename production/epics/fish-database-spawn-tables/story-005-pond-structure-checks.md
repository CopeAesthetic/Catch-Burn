# Story 005: Pond structure checks

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (data rules 0–4)
**Requirement**: `TR-fish-database-spawn-tables-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Each database owns its checks as a pure function `check(parsed, report)`, unit-tested on fixture files under `tests/fixtures/data/`, with one failing fixture per data rule. Ordered lists (entries in a pond) are JSON arrays. A failed check is reported, never repaired, and the database moves Unloaded → Checking → Failed.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version); APIs LOW
**Engine Notes**: Counts are JSON numbers (floats); check integral before use.

**Control Manifest Rules (this layer)**:
- Required: Each database's checks are a pure function, unit-tested on fixtures, one failing fixture per rule. Ordered content is a JSON array.
- Forbidden: Never repair or clamp bad content.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/fish-database-spawn-tables.md`, scoped to this story:*

- [ ] **AC-2:** one pond with 2 Commons fails, the report naming the pond and the broken count (rule 1: 3 Common, 2 Uncommon, 2 Rare, 1 Epic, 1 Legendary, 1 Lost Legend).
- [ ] **AC-3:** a species appearing twice in a pond fails, naming the pond and species.
- [ ] **AC-4:** an entry whose minimum weight is 0, or whose maximum is not above its minimum, fails, naming the entry.
- [ ] **AC-38:** exactly 1 valid pond reaches Ready, reporting 1 pond and 10 entries; 0 ponds fails with "no ponds".

---

## Implementation Notes

- Rule 4 asks that every rule be checked and reported, not just the first broken one: the report collects all errors.
- An entry's own weight range overrides its species' (Core Rules: Pond entry).

---

## Out of Scope

- Story 006: references, tags, areas and junk
- Story 007: knobs and tier weights

---

## Files

- src/fish_db/fish_db_check.gd
- tests/unit/fish_db/fish_db_pond_checks_test.gd
- tests/fixtures/data/fish_db/

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fish_db/fish_db_pond_checks_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-001-data-reader-and-report.md`
- Unlocks: `story-006-references-tags-areas-junk.md`, `story-008-records-states-and-refusals.md` (in `production/epics/fish-database-spawn-tables/`)
