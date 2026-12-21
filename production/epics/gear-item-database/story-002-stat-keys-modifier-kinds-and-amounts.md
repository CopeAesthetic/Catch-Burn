# Story 002: Stat keys, modifier kinds and amounts

> **Epic**: Gear & Item Database
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/gear-item-database.md` (data rules 2, 3, 9; "Modifiers and stat keys")
**Requirement**: `TR-gear-item-database-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Stat keys and their bands live in `gear.json`; `GearDB.check` is a pure function that reports every failure by file, path and rule and never repairs. An `int` field holding a fractional number must fail (JSON numbers parse as `float`).
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version; no engine-reference file covers `JSON` or `FileAccess` reading)
**Engine Notes**: None beyond story 001.

**Control Manifest Rules (this layer)**:
- Required: Each database owns a pure `check(parsed, report)` with one failing fixture per data rule.
- Forbidden: Never clamp, default or repair a failed content check. Adding a stat key is a Pillar 1 change, never a code edit.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/gear-item-database.md`, scoped to this story:*

- [ ] **AC-3:** a modifier on an unknown stat key, or a percent modifier on `hookset_window`, fails the check and the report names the item and the key.
- [ ] **AC-4:** a factor of 0.1 or of 5 fails the check and the report names the item.
- [ ] **AC-28:** a percent modifier of −0.6 or +1.1, or a per-key `pct_floor` of −1.0, fails the check and the report names the item or key.

---

## Implementation Notes

- The stat-key table (kinds allowed per key, owner of the base) is data in `gear.json`; the check reads the kinds from it, so no key is written in code.
- Factors only on smoking items and the mask (rule 3); a factor on any other kind fails with the item named.
- Ranges: factor 0.25–4, percent −0.5 to +1.0 per modifier.

---

## Out of Scope

- Story 003: lure tags, knob ranges, food amounts
- Stories 006–008: how `resolve` uses the bands

---

## Files

- src/gear_db/gear_db_check.gd
- tests/unit/gear_db/gear_db_modifier_checks_test.gd
- tests/fixtures/data/gear_db/

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/gear_db/gear_db_modifier_checks_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/gear-item-database/story-001-catalogue-ids-ladders-starting-kit.md`
- Unlocks: `story-004-load-states-order-and-refused-calls.md`, `story-006-percent-stacking-and-bands.md`
