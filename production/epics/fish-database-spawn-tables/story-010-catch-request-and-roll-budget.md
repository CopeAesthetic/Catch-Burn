# Story 010: Catch request, draw order, repeatability and roll budget

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (How a cast becomes a catch; Draws, in order; Co-op)
**Requirement**: `TR-fish-database-spawn-tables-002`, `-003`, `-004`, `-005` (the roll budget, a first-story criterion per the epic)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0004 for the pure content API)
**ADR Decision Summary**: `FishDB.roll(request: CatchRequest, rng: RandomNumberGenerator) -> CatchResult` is pure: no per-player state, and the random source is always passed in. In the game the caller passes Session's `&"catch"` stream; the host rolls every catch (a guest's request carries the guest's own inputs). The result carries ids, never records.
**ADR Version**: 2026-12-14 (ADR-0002, ADR-0004)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version); APIs LOW
**Engine Notes**: `RandomNumberGenerator.randf()` gives [0, 1).

**Control Manifest Rules (this layer)**:
- Required: Random draws come from a named Session stream passed in; the host rolls every catch. Saves, events and `CatchResult` carry ids.
- Forbidden: Never create a `RandomNumberGenerator` inside the roll.
- Guardrail: 10,000 rolls back to back < 1 s on min-spec (0.1 ms each).

---

## Acceptance Criteria

*From GDD `design/gdd/fish-database-spawn-tables.md`, scoped to this story:*

- [ ] **AC-28:** two random sources built from the same seed, given the same sequence of requests, produce identical lists of catch results.
- [ ] **AC-49:** a Ready database with the full-game fixture makes 10,000 back-to-back requests in under 1 s on the M1 min-spec Mac (recorded in `production/qa/evidence/`).
- [ ] A cast takes its draws in the GDD's fixed order, one per step passed, including steps with a single outcome; each pick runs in data order and takes the first choice whose running share passes the draw (checked with a fixture source that logs its draws).

---

## Implementation Notes

- `CatchRequest`: pond, effective tier, Chill state, logged set, lure bias (tag and multiplier, or none), Lost Legend due, YAK LOCK bonus due. Bite Timing assembles it.
- `CatchResult` is Event Hub story 002's record; this story fills it (fish or junk, id, rarity, weight, weight fraction, trophy, flag spent).
- Build the skeleton with tier 1–4 rarity and entry picks at their simplest; stories 011–018 fill in each rule and formula with its own ACs. Re-run AC-49 after story 018.
- AC-34 (two guests resolved in slot order) waits on Multiplayer.

---

## Out of Scope

- Stories 011–018: each rule and formula
- Multiplayer (Alpha): AC-29, AC-34

---

## Files

- src/fish_db/fish_db.gd
- src/fish_db/catch_request.gd
- src/fish_db/spawn_roll.gd
- tests/unit/fish_db/fish_db_roll_repeatability_test.gd
- production/qa/evidence/fish-db-roll-budget.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fish_db/fish_db_roll_repeatability_test.gd` — must exist and pass; AC-49's timing recorded

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-007-fish-db-knobs-and-tier-weights.md`, `story-008-records-states-and-refusals.md`, `story-009-mvp-content-and-fixture.md` (in `production/epics/fish-database-spawn-tables/`); `production/epics/event-hub/story-002-catch-result-record.md`
- Unlocks: stories 011–018 in `production/epics/fish-database-spawn-tables/`
