# Story 007: The logged set for catch requests

> **Epic**: Fishing Log & Unc
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fishing-log-unc.md` (rule 6: queries)
**Requirement**: `TR-fishing-log-unc-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `logged_set(player, pond)` is a query Bite Timing (built later) calls on this module (built earlier); a query is side-effect free. ADR-0003 names the call but not its shape (the epic's partial coverage): this story fixes it as an `Array[StringName]` of the entry ids logged in that pond, which Bite Timing puts in every catch request.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Return a typed array and never a live reference to internal storage.

**Control Manifest Rules (this layer)**:
- Required: Queries are side-effect free and typed.
- Forbidden: Never hand out a reference the caller can mutate.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/fishing-log-unc.md`, scoped to this story:*

- [ ] **AC-13:** with Pumpkinseed logged at Lil' Puffin' Pond, when Bite Timing (or its stub) builds a catch request the request's logged set is exactly {Pumpkinseed's id}, and the Fish Database's AC-20 shares hold over 100,000 sober catches.

---

## Implementation Notes

- The shape is a snapshot copy; a later landing does not alter a set already handed out.
- The 100,000-catch share check reuses the Fish Database fixture and its injected random source; do not duplicate its maths.

---

## Out of Scope

- Bite Timing epic: building the request
- Fish Database epic: the roll and its shares

---

## Files

- src/fishing_log_unc/fishing_log_unc.gd
- tests/integration/fishing_log_unc/fishing_log_unc_logged_set_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/fishing_log_unc/fishing_log_unc_logged_set_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fishing-log-unc/story-001-rows-and-new-game.md`; `production/epics/fish-database-spawn-tables/story-017-formula-2-entry-pick-and-lure.md`
- Unlocks: None
