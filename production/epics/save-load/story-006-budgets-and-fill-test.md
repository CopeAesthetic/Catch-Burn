# Story 006: Section budgets and the fill test

> **Epic**: Save/Load (Repack)
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/save-load.md` (the 20 KB record budget; AC-25)
**Requirement**: `TR-save-load-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership
**ADR Decision Summary**: Every section declares `budget_bytes`. Player sections share the 20 KB record: Fishing Log & Unc 10 KB, Inventory & Storage 8 KB, every other player section together 2 KB; `close_registration()` asserts the player budgets sum to at most 20 KB minus 256 bytes of record fields. World sections declare their own (Deliveries 100 KB; `day`, `rng`, `area` a few hundred bytes). The CI fill test fills every section with its owner's worst-case fixture and fails on any section over budget or a record over 20 KB. In a debug build `snapshot()` warns once per section over budget.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW
**Engine Notes**: Size is `to_utf8_buffer().size()` of the canonical string.

**Control Manifest Rules (this layer)**:
- Required: Every section declares `budget_bytes` and supplies a worst-case fixture to the CI fill test.
- Forbidden: None specific.
- Guardrail: player record ≤ 20,480 bytes; each section ≤ its `budget_bytes`.

---

## Acceptance Criteria

*From ADR-0008 Decision 6 and Validation Criteria, and GDD AC-25 (budget part), scoped to this story:*

- [ ] `close_registration()` fails, naming the sections, when the player budgets sum to more than 20,480 − 256 bytes; it passes at exactly that sum.
- [ ] The fill test in `tests/integration/save_registry/` loads each registered section's worst-case fixture, measures it, and fails on a section over its budget or a record over 20 KB; with fake sections it passes, and a planted 10,241-byte fake log fixture fails it.
- [ ] A debug `snapshot()` warns once per over-budget section, not once per snapshot.

---

## Implementation Notes

- The fixtures live with their owners' stories (`tests/fixtures/save_registry/<section>_worst_case.json`, e.g. Day, Night & Sleep story 009, Scene Flow story 008); the test discovers them by section name, so a registered section with no fixture fails the test.
- AC-25's timing and file-size parts are story 013.

---

## Out of Scope

- Story 013: write time and file size on min-spec
- Each owner epic: its own worst-case fixture

---

## Files

- src/save/save_registry.gd
- tests/integration/save_registry/save_registry_fill_test.gd
- tests/fixtures/save_registry/

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/save_registry/save_registry_fill_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/save-load/story-002-plain-values-and-canonical-form.md`
- Unlocks: `production/epics/save-load/story-013-save-write-performance.md`
