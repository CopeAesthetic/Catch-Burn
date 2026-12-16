# Story 011: Player save section: round trip and size

> **Epic**: Inventory & Storage
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/inventory-storage.md` (rule 2; AC-26)
**Requirement**: `TR-inventory-storage-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership
**ADR Decision Summary**: Inventory registers one `PLAYER` section, `inventory` (8 KB budget, `catch_up_step` 1), in its own `setup` with bound-method Callables. `to_plain` returns only plain values (compact shapes: arrays of short ids and ints); `from_plain` validates and clamps, accepts an integral `float` for every `int` and an `int` for every `float`, keeps unknown ids, and raises no event. A section's size is the UTF-8 byte length of its canonical JSON form; the CI fill test fails on a section over budget.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW at MVP (in memory; only `JSON` and core types)
**Engine Notes**: Every JSON number parses as `float`: apply the integral check before `assign()` into a typed array (`assign()` truncates `1.5` silently). Never save a `StringName` (written as `String`).

**Control Manifest Rules (this layer)**:
- Required: Every round-trip test passes the snapshot through `JSON.stringify` (full precision) and `JSON.new().parse()` before `restore`, and compares canonical forms. Every section declares `budget_bytes` and supplies a worst-case fixture to the CI fill test.
- Forbidden: Never let `to_plain` return a node, `StringName`, NaN, INF or a 64-bit JSON number; never compare saves with raw `==`.
- Guardrail: `inventory` section ≤ 8 KB.

---

## Acceptance Criteria

*From GDD `design/gdd/inventory-storage.md` and ADR-0008, scoped to this story:*

- [ ] **AC-2:** with a player holding 3 catches (one spoiled, one trophy, one junk), 2 Cooler stacks (a flower of 5,000 mg and 3 of a food), a non-starter rod equipped and 1 strain in the dresser, saving and loading the section gives every value equal to before, the stringer's catches in the same landing order, Cooler amounts as whole milligrams, and a saved section holding only ids, numbers, booleans and strings.
- [ ] **AC-26:** the worst-case player section (18 catches, 12 full Cooler stacks, all 256 dresser stacks, every food and beer in the fridge, every gear item owned) is 8 KB or less as written (canonical form), checked by the fill-test fixture.

---

## Implementation Notes

*Derived from GDD rule 2 and ADR-0008 Decisions 2, 3, 6:*

- A catch is saved as pond-entry or junk id, rarity, weight, weight fraction, trophy, spoiled, appraised, and the day landed; the stringer as an ordered list, oldest first. A stack is a compact row: strain id, form, whole mg (about 12–15 bytes), or food id and count. Gear is ids owned plus the id in each Tackle Box slot.
- Worst case estimate about 7 KB; at 50 bytes a stack it would be 15–17 KB, so the compact row format is mandatory. If it cannot reach about 15 bytes a stack, raise it with Save/Load (GDD Open Question 6, closed by ADR-0008 with 8 KB).
- Register `catch_up` (story 009's Callable) with `catch_up_step = 1`; register `new_game` (story 001). Supply the worst-case fixture for the fill test (`tests/integration/save_registry/`).

---

## Out of Scope

- Story 012: loading data with retired ids, unknown items, or over-capacity counts
- Save/Load epic: slots, files, the fill test harness itself

---

## Files

- src/inventory_storage/inventory_storage.gd
- src/inventory_storage/inventory_section.gd
- tests/unit/inventory_storage/inventory_storage_section_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/inventory_storage/inventory_storage_section_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/save-load/story-001-section-registration.md`, `story-002-plain-values-and-canonical-form.md`, `story-006-budgets-and-fill-test.md`; `production/epics/inventory-storage/story-009-overnight-spoilage-and-guest-catch-up.md`
- Unlocks: `story-012-load-repair.md`, `story-014-main-wiring.md` (in `production/epics/inventory-storage/`)
