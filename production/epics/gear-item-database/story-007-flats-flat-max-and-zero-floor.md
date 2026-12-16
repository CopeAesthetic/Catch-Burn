# Story 007: Flats, `flat_max` and the floor at zero

> **Epic**: Gear & Item Database
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/gear-item-database.md` (Formula 1: flat part; data rule 10)
**Requirement**: `TR-gear-item-database-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: As story 006: `resolve` is pure, the bands are data, and the data check refuses any value outside its safe range by name.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Tolerance 0.0001 on float compares.

**Control Manifest Rules (this layer)**:
- Required: Each data rule has a failing fixture; `resolve` reads only its arguments and its data.
- Forbidden: Never write a `flat_max` or any amount in code.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/gear-item-database.md`, scoped to this story:*

- [ ] **AC-10 and AC-13:** `hookset_window` base 1.5 with +0.2 flat resolves to 1.7; base 1.5 with a flat of −3 resolves to 0 (never negative).
- [ ] **AC-14:** with an empty loadout, every stat key resolved with base 7 returns exactly 7.
- [ ] **AC-27:** `hookset_window` base 1.5 with three +0.2 flats and `flat_max` 0.5 resolves to 2.0; data with one item at +0.6 on `hookset_window`, a stackable flat key with no `flat_max`, `flat_max` 0 or 1.2 on `hookset_window`, or 5 on `line_forgiveness` fails the check and the report names the item or key.

---

## Implementation Notes

- Formula: `max(0, base + min(Σflat, flat_max))`; `flat_max` applies only to `hookset_window` and `line_forgiveness`, elsewhere unlimited.
- A base of 0 stays 0 under percent or factor, but flats still add (the ladder keys rely on it).
- Safe ranges: `hookset_window` 0.1–1.0 s, `line_forgiveness` 1–4 (data rule 10).

---

## Out of Scope

- Story 008: factors
- Story 009: ladders (best step only)

---

## Files

- src/gear_db/gear_db.gd
- src/gear_db/gear_db_check.gd
- tests/unit/gear_db/gear_db_resolve_flat_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/gear_db/gear_db_resolve_flat_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/gear-item-database/story-006-percent-stacking-and-bands.md`
- Unlocks: `story-009-loadouts-ladders-rods-and-players.md`
