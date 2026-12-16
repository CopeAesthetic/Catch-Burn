# Story 001: One row per pond entry, new game and unknown ids

> **Epic**: Fishing Log & Unc
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fishing-log-unc.md` (rules 1, 2, 7; Edge Cases: data and saves)
**Requirement**: `TR-fishing-log-unc-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (with ADR-0004 for the stable ids)
**ADR Decision Summary**: Per-player signals carry the `int` slot first, and entries are the Fish Database's stable `StringName` ids, loaded once at step 3 into read-only records. A module pulls initial state by query in `setup()`, never from a build-time event. Which entries a pond, rarity or area holds is read from the Fish Database, never stored here.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Per-player state keyed by the `int` slot; stable ids only; counting comes from the data, never from constants (9, 36 and 320 are the data's numbers).
- Forbidden: Never store "the player" as one value; never call a module built later.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/fishing-log-unc.md`, scoped to this story:*

- [ ] **AC-1:** on a new game with the MVP data the log has exactly 10 rows, every `caught` and `sold` is 0, every `best_lb` is unset and `logged_count(every entry)` is 0.
- [ ] **AC-23:** a saved row for an entry id not in the data is kept but counted nowhere, a `fish_landed` for an unknown id changes nothing, and one warning names each id.

---

## Implementation Notes

- A row keeps `caught`, `sold`, `best_lb`, `best_trophy`, `first_day`; an entry is logged when `caught >= 1` and there is no other flag.
- Rows are built from the Fish Database's pond entries at `new_game(player)`, one per entry (10 in the MVP's one pond, 320 in the full game); the Fish Database is passed to `setup()`.
- `logged_count(S)` and `complete(S)` follow Formula 1: an empty scope is never complete.

---

## Out of Scope

- Story 002: what a landing does to a row
- Story 011: the save section (an unknown id's row survives load here as plain data)

---

## Files

- src/fishing_log_unc/fishing_log_unc.gd
- src/fishing_log_unc/log_row.gd
- tests/unit/fishing_log_unc/fishing_log_unc_rows_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fishing_log_unc/fishing_log_unc_rows_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/session-composition/story-001-session-players-and-stream-seeds.md`; `production/epics/fish-database-spawn-tables/story-009-mvp-content-and-fixture.md`
- Unlocks: `story-002-landing-logs-an-entry.md`, `story-007-logged-set-for-catch-requests.md` (in `production/epics/fishing-log-unc/`)
