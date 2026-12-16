# Story 011: Lure tag and bias read

> **Epic**: Gear & Item Database
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/gear-item-database.md` (Core Rules "The lure's bias")
**Requirement**: `TR-gear-item-database-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: The lure's bias is not a stat key. A lure carries one species tag from the Fish Database's closed list and a bias of 1 to `lure_bias_cap`; Bite Timing reads it from the loadout and passes it in its catch request, and Fish DB never calls Gear. Content databases are pure and injected.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Pure content API; callers pass what the database needs.
- Forbidden: Never call a module built later.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/gear-item-database.md`, scoped to this story:*

- [ ] **AC-24:** with a `trout` lure of bias 3 equipped, asking for the equipped lure's tag and bias returns tag `trout` and bias 3; with the lure slot empty it returns none.
- [ ] `resolve` with the key `lure_bias` (or any tag or bias name) is refused as an unlisted stat key, because the bias is not a stat key.

---

## Implementation Notes

- Expose `lure_of(loadout) -> {tag: StringName, bias: float}` (or an empty result for none); Bite Timing's catch request carries it.
- A retired lure reads as none (story 010).

---

## Out of Scope

- Bite Timing: assembling the catch request
- Fish DB: how the bias changes the pick (Fish DB story 017)

---

## Files

- src/gear_db/gear_db.gd
- tests/unit/gear_db/gear_db_lure_read_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/gear_db/gear_db_lure_read_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/gear-item-database/story-003-lure-tags-knobs-and-food-amounts.md`, `story-004-load-states-order-and-refused-calls.md`
- Unlocks: None
