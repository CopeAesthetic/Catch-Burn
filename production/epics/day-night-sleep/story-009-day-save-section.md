# Story 009: Day save section

> **Epic**: Day, Night & Sleep
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/day-night-sleep.md` (rule 10; Edge Cases on load)
**Requirement**: `TR-day-night-sleep-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership
**ADR Decision Summary**: Day, Night & Sleep registers one world section, `day` (256 B budget), in its own `setup`, with bound-method Callables. `to_plain` returns only plain values; `from_plain` validates and clamps as the GDD says (`time_of_day` into 6.0–24.0), accepts an integral `float` for every `int`, and raises no event. A section's `version` goes up whenever its shape changes.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW (ADR-0008: in memory at MVP; only `JSON` and core types)
**Engine Notes**: Every JSON number parses as `float`; `day_number` needs the integral check before conversion.

**Control Manifest Rules (this layer)**:
- Required: A module registers at most one section per scope it owns, in its own `setup`. Section Callables are bound methods. Every round-trip test passes the snapshot through `JSON.stringify` (full precision) and `JSON.new().parse()` before `restore`. Every section declares `budget_bytes` and supplies a worst-case fixture to the CI fill test.
- Forbidden: Never let `to_plain` return a node, `StringName`, NaN, INF or a 64-bit JSON number. Never compare saves with raw `==`.
- Guardrail: `day` section ≤ 256 bytes.

---

## Acceptance Criteria

*From GDD `design/gdd/day-night-sleep.md` and ADR-0008, scoped to this story:*

- [ ] **AC-16:** a save at day 3, 15.5 loads as day 3, 15.5; `time_of_day` 30.0 loads as 24.0 and the overnight starts; 2.0 loads as 6.0; with `day_length_s` changed between save and load, `time_of_day` is unchanged.
- [ ] The section round-trips through `JSON.stringify` (full precision) and `JSON.new().parse()` and compares equal in canonical form; `from_plain` raises no event and returns an error for data it cannot use.
- [ ] The section's worst-case fixture is ≤ 256 bytes; `new_game()` gives day 1 at 6.0.

---

## Implementation Notes

*Derived from ADR-0008 Decisions 2, 3 and 6:*

- Shape: `{"day_number": int, "time_of_day": float}` plus the section `version`. Warnings already passed are not replayed on load (story 004 re-arms from `time_of_day`).
- A save at exactly 24.0 starts the overnight on load; Midnight Grace is not saved (a catch in progress is not saved), so loading in it starts the overnight at once.
- Uses Save/Load's `SaveRegistry` (built at step 5, before this module).

---

## Out of Scope

- Save/Load epic: the registry, `snapshot()`, `restore()`
- ADR-0012 (Accepted 2026-12-16): files on disk

---

## Files

- src/day_night_sleep/day_night_sleep.gd
- tests/unit/day_night_sleep/day_night_sleep_save_section_test.gd
- tests/fixtures/save_registry/day_worst_case.json

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/day_night_sleep/day_night_sleep_save_section_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/day-night-sleep/story-003-phases-and-published-values.md`; `production/epics/save-load/story-001-section-registration.md`
- Unlocks: `production/epics/day-night-sleep/story-014-quit-during-overnight.md`
