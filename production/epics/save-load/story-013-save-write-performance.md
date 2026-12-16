# Story 013: Save write performance

> **Epic**: Save/Load (Repack)
> **Status**: Blocked — BLOCKED: ADR-0012 (save file format, atomic write and threading) is not written; whether the write runs off the main thread decides whether the frame budget can hold. Run `/architecture-decision` for ADR-0012, accept it, then add it to this story's ADR fields.
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/save-load.md` (rule 10; AC-25)
**Requirement**: `TR-save-load-004` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0012 (not written), with ADR-0008 for the budgets
**ADR Decision Summary**: ADR-0008 sets the per-section budgets and the 20 KB record; ADR-0012's encoding may make sections smaller, never larger. The write method and threading are ADR-0012's.
**ADR Version**: 2026-12-16 (ADR-0008); ADR-0012 unversioned (not written)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW for the registry; threading is ADR-0012's
**Engine Notes**: None until ADR-0012.

**Control Manifest Rules (this layer)**:
- Required: Every section stays within its `budget_bytes`.
- Forbidden: None specific.
- Guardrail: no frame > 16.67 ms during a save; write ≤ 1 s; file < 2 MB.

---

## Acceptance Criteria

*From GDD `design/gdd/save-load.md`, scoped to this story:*

- [ ] **AC-25 (timing and size):** a save with the host's record and 24 guest records each at 20 KB, plus 100 KB of world sections, written as a wake-up save on the M1 min-spec Mac, has no frame over 16.67 ms, finishes within 1 s, and is under 2 MB; the measured numbers are recorded in `production/qa/evidence/`.

---

## Implementation Notes

- Reuse story 006's worst-case fixtures, multiplied to 24 guests.
- The budget part of AC-25 is story 006.

---

## Out of Scope

- Story 006: per-section budgets

---

## Files

- tests/integration/save_load/save_load_write_performance_test.gd
- production/qa/evidence/save-write-performance.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/save_load/save_load_write_performance_test.gd` OR playtest doc, with the measured run retained

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: ADR-0012 (not written); `production/epics/save-load/story-006-budgets-and-fill-test.md`, `story-011-atomic-write-backup-checksum.md`
- Unlocks: None
