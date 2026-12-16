# Story 001: Strain data and load checks

> **Epic**: Strains & Unlock Chain
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/strains-unlock-chain.md` (rules 1, 2)
**Requirement**: `TR-strains-unlock-chain-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: The strain catalogue is content in `res://data/content/strains.json`, one row per strain (`id`, `name`, `pond`, `tier`). It loads at build step 3 after Fish DB and is checked against Fish DB's ponds; cross-references are by id and each is checked to exist. A refused load reports the file, row and field. Content holds no tuning knobs.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: The strain catalogue loads after Fish DB and is checked against its ponds.
- Forbidden: No strain facts hardcoded in GDScript.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/strains-unlock-chain.md`, scoped to this story:*

- [ ] **AC-1:** strain data with four strains per pond, one of each tier, loads; a pond with no tier-3 strain, a pond with two tier-2 strains, and a strain naming a pond Fish Database does not have are each refused, naming the pond (or the strain `id`) and the tier.
- [ ] **AC-2:** Bluegill Dream as a flower and as a concentrate give identical `tier_of`, `pond_of`, `can_buy` and `tier_for` answers, and the strain row has no form field.

---

## Implementation Notes

- `StrainCatalogue.check(fish_db, report)` is the validator; each fault is its own fixture.
- Form is a property of the Inventory item, not the strain row; the functions here take a strain id only.
- Lookups (`tier_of`, `pond_of`) land here as simple reads; `can_buy` and `tier_for` bodies are stories 005 and 002 (use stubs that ignore form for AC-2).

---

## Out of Scope

- Story 002: `tier_for`
- Story 005: `can_buy`
- Content for ponds beyond Lil' Puffin' Pond

---

## Files

- src/strains/strain_catalogue.gd
- data/content/strains.json
- tests/unit/strains/strains_data_check_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/strains/strains_data_check_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-005-pond-structure-checks.md`
- Unlocks: stories 002–008 in `production/epics/strains-unlock-chain/`
