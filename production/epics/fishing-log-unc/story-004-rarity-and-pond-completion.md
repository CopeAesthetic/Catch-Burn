# Story 004: Rarity and pond completion

> **Epic**: Fishing Log & Unc
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fishing-log-unc.md` (rules 6, 7; Formula 1)
**Requirement**: `TR-fishing-log-unc-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `rarity_completed(player, pond, rarity)` and `pond_completed(player, pond)` are announced by the log with plain `StringName` ids from the Fish Database; the log decides nothing about what completion unlocks.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Completion is computed from the Fish Database's data at run time, not from stored counts.
- Forbidden: Never hardcode 9, 36 or 320.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/fishing-log-unc.md`, scoped to this story:*

- [ ] **AC-8:** with Pumpkinseed and Yellow Perch logged, landing the Brown Bullhead emits `rarity_completed(Lil' Puffin' Pond, Common)` exactly once, the Common count reads 3 of 3 and the pond 3 of 9; landing another Brown Bullhead emits no `rarity_completed`.
- [ ] **AC-9:** with a stub data source handed straight to the log (one pond and no Epic entry), landing every other entry never emits `rarity_completed` for Epic and `complete(Epic scope)` is false.
- [ ] **AC-10:** with all 9 non-Lost-Legend entries logged and the Lost Legend not, `pond_completed` has been emitted once; with the Lost Legend logged and one Common not, `pond_completed` has not been emitted.

---

## Implementation Notes

- A pond's completion is "all its non-Lost-Legend entries", not 9. A Lost Legend never emits `rarity_completed` (it is the only entry of its rarity in its pond; `entry_logged` reports it).
- Milestones fire only if their key is not in the milestone set (story 006 supplies the set; use a plain `Dictionary` here until it lands).

---

## Out of Scope

- Story 005: area and log completion and the fixed event order
- Story 006: the persistent milestone set

---

## Files

- src/fishing_log_unc/fishing_log_unc.gd
- src/fishing_log_unc/scopes.gd
- tests/unit/fishing_log_unc/fishing_log_unc_completion_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fishing_log_unc/fishing_log_unc_completion_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fishing-log-unc/story-002-landing-logs-an-entry.md`
- Unlocks: `story-005-area-log-completion-and-event-order.md`, `story-006-milestone-set-and-has-reached.md` (in `production/epics/fishing-log-unc/`)
