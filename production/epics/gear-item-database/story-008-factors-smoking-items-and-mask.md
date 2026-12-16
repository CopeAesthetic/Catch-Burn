# Story 008: Factors: smoking items and the Gas Mask

> **Epic**: Gear & Item Database
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/gear-item-database.md` (Formula 1: factor part; Formula 2)
**Requirement**: `TR-gear-item-database-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: As story 006: `resolve` is pure and the factor values are data.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Tolerance 0.0001 on float compares.

**Control Manifest Rules (this layer)**:
- Required: Factors are data (Formula 2 table).
- Forbidden: Never write a factor in code.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/gear-item-database.md`, scoped to this story:*

- [ ] **AC-15:** base 1 with the Dab Rig and the Gas Mask resolves `chill_per_hit` to 6.0 and `grams_per_hit` to 2.0; with the One Hitter alone, 1.0 and 0.5.
- [ ] **AC-29:** with the Gas Mask equipped and the smoking slot empty, `chill_per_hit` base 1 resolves to 1.0; with the One Hitter also equipped, 2.0.

---

## Implementation Notes

- The mask's factors count only while a smoking item is equipped (Formula 1).
- Formula: `… × Πfactor`; with legal data the product is 0.0625–16, with shipped data 0.5–6.

---

## Out of Scope

- Chill Meter & Smoking: using the resolved values and the F-press refusals (AC-19, AC-30, AC-31 are in that epic)

---

## Files

- src/gear_db/gear_db.gd
- tests/unit/gear_db/gear_db_resolve_factor_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/gear_db/gear_db_resolve_factor_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/gear-item-database/story-006-percent-stacking-and-bands.md`, `story-005-starter-data-and-renames.md`
- Unlocks: `story-009-loadouts-ladders-rods-and-players.md`
