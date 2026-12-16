# Story 001: Catalogue checks: ids, ladders and the starting kit

> **Epic**: Gear & Item Database
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/gear-item-database.md` (data rules 1, 5, 6)
**Requirement**: `TR-gear-item-database-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Gear lives in `res://data/content/gear.json`, read only through `DataReader`. Each database owns a pure `check(parsed, report)`, unit-tested on fixtures, one failing fixture per data rule. Errors are collected in a `DataReport` naming file, path and rule, never repaired. Ordered lists are JSON arrays; ids are snake_case strings converted to `StringName` and never reused.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version; no engine-reference file covers `JSON` or `FileAccess` reading)
**Engine Notes**: This story is checks on already-parsed Dictionaries, so only `DataReport` and typed Dictionaries are touched.

**Control Manifest Rules (this layer)**:
- Required: Each database owns a pure `check(parsed, report)`, unit-tested on fixtures under `tests/fixtures/data/`, one failing fixture per data rule.
- Forbidden: Never clamp, default or repair a failed content check. Never write an item, modifier or amount in code.
- Guardrail: parse and check all content in a few milliseconds at boot (measured in Fish DB story 009).

---

## Acceptance Criteria

*From GDD `design/gdd/gear-item-database.md`, scoped to this story:*

- [ ] **AC-2:** test data with two items sharing an id fails the check and the report names the id.
- [ ] **AC-6:** test data in which the Hard-Side Cooler has 4 stash slots (not above the Lunchbox), or a ladder has two starters, fails the check and the report names the ladder.
- [ ] **AC-35:** test data whose starting kit names a missing item id, or puts the Lunchbox in the rod slot, fails the check and the report names the starting-kit entry.

---

## Implementation Notes

- `GearDBCheck.check(parsed, report)` runs the rules in this story only; stories 002 and 003 add theirs to the same function.
- A ladder is strictly better step by step on every stat it changes; the ladder values come from Formula 3 and are data.
- Ids are `StringName`; a retired item still counts for the duplicate-id check.
- Fixtures: one failing file per rule under `tests/fixtures/data/gear_db/`.

---

## Out of Scope

- Story 002: stat keys, modifier kinds and amounts
- Story 003: lure tags, knobs, food amounts
- Story 005: the shipped starter data

---

## Files

- src/gear_db/gear_db_check.gd
- tests/unit/gear_db/gear_db_catalogue_checks_test.gd
- tests/fixtures/data/gear_db/

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/gear_db/gear_db_catalogue_checks_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-001-data-reader-and-report.md`
- Unlocks: `story-002-stat-keys-modifier-kinds-and-amounts.md`, `story-003-lure-tags-knobs-and-food-amounts.md`
