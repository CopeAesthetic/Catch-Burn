# Story 011: The log's save section, load catch-up and the in-memory MVP

> **Epic**: Fishing Log & Unc
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fishing-log-unc.md` (rule 6; Edge Cases: data and saves)
**Requirement**: `TR-fishing-log-unc-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership
**ADR Decision Summary**: The log registers one `PLAYER` section, `fishing_log` (10 KB budget), in its own `setup` with bound-method Callables, in memory at MVP (nothing touches disk). Compact shapes are expected: an array of rows that are arrays of short ids and ints, about 30 bytes a row so 320 rows fit 10 KB. `from_plain` validates, accepts an integral `float` for every `int`, keeps unknown ids, and raises no event. A missing section calls `new_game`.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW at MVP (only `JSON` and core types)
**Engine Notes**: Every JSON number parses as `float`: the integral check applies before conversion to `int`.

**Control Manifest Rules (this layer)**:
- Required: Every round-trip test passes the snapshot through `JSON.stringify` (full precision) and `JSON.new().parse()` and compares canonical forms. Sections declare `budget_bytes` and supply a worst-case fixture to the CI fill test.
- Forbidden: Never let `to_plain` return a `StringName`, node, NaN or INF; never raise an event from `from_plain`.
- Guardrail: `fishing_log` section < 10 KB.

---

## Acceptance Criteria

*From GDD `design/gdd/fishing-log-unc.md`, scoped to this story:*

- [ ] **AC-22:** a log with 5 logged rows, one story unlocked, title step 1, a previous Ask Unc line and a milestone set holding a completed rarity and pond, saved and loaded, has every row, the story, the step, the previous line and the set identical and emits no milestone event on load. A section with rows but no milestone set adds the milestones its rows satisfy silently. A section with a milestone set and a data update that removes the one unlogged Common of a pond whose other entries are logged keeps `has_reached` that pond's key true and emits no `pond_completed`. A save with no Fishing Log section loads as an empty log and play continues.
- [ ] **AC-28:** a saved section whose rows meet title step 2 with a saved step of 1, and Les Anderson's King logged with its story locked, loads with step 2 and the story unlocked and emits no `title_raised` or `story_unlocked`; with default thresholds and a data update from 10 to 40 entries, a player whose saved step is 7 loads still showing step 7's title.

---

## Implementation Notes

- At MVP the section is in memory (ADR-0008 D1, TR-005): the round-trip goes through `SaveRegistry.snapshot()` / `restore()` with JSON in between.
- The section saves rows, the milestone set, the shown title step as an index, unlocked stories and the previous Ask Unc line id. A strain-triggered story cannot be back-filled.
- Register `fishing_log` in `setup` (budget 10 KB, no catch-up) and supply the worst-case fixture (full 320-entry log, every milestone) for `tests/integration/save_registry/`.

---

## Out of Scope

- Story 012: the 0.5 ms landing time and the measured section size
- Save/Load epic: slots, files and the fill-test harness

---

## Files

- src/fishing_log_unc/fishing_log_unc.gd
- src/fishing_log_unc/log_section.gd
- tests/integration/fishing_log_unc/fishing_log_unc_section_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/fishing_log_unc/fishing_log_unc_section_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fishing-log-unc/story-006-milestone-set-and-has-reached.md`, `story-008-title-steps.md`, `story-009-unc-stories.md`; `production/epics/save-load/story-001-section-registration.md`, `story-004-restore-upgrades-and-refusals.md`
- Unlocks: `story-012-landing-time-and-section-size.md`, `story-013-main-wiring.md` (in `production/epics/fishing-log-unc/`)
