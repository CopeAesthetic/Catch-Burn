# Story 012: Landing time and section size

> **Epic**: Fishing Log & Unc
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fishing-log-unc.md` (AC-25)
**Requirement**: `TR-fishing-log-unc-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership
**ADR Decision Summary**: Each section declares a byte budget and its owner supplies a worst-case fixture; the CI fill test measures the canonical JSON length and fails a section over budget; Fishing Log & Unc has 10 KB inside the 20 KB record. The per-landing time (0.5 ms) is in no ADR and is this story's acceptance criterion.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW at MVP
**Engine Notes**: Time with `Time.get_ticks_usec()` over many landings and report the maximum, not the mean.

**Control Manifest Rules (this layer)**:
- Required: Performance tests state thresholds and fail if exceeded; min-spec is Mac M1 / GTX 1060-class.
- Forbidden: Never disable the test to make CI pass.
- Guardrail: ≤ 0.5 ms per landing; section ≤ 10 KB.

---

## Acceptance Criteria

*From GDD `design/gdd/fishing-log-unc.md`, scoped to this story:*

- [ ] **AC-25:** with full-game data and a log with every entry logged and every milestone reached, 1,000 landings applied on min-spec hardware (platform decision 2026-12-14) take no more than 0.5 ms each, and the saved player section's size is measured and recorded with the save format in use. The gate is under 10 KB; it is advisory until the format settles (ADR-0008 closes the budget at 10 KB with compact rows).

---

## Implementation Notes

- Record the measured numbers in `production/qa/evidence/fishing-log-landing-time.md`.
- If a landing exceeds 0.5 ms, the likely cost is recomputing scope completion on every landing: cache per-scope logged counts and update them on a first catch only.
- The Steam Deck-class run is deferred with the Steam Deck platform (Mac and Windows first).

---

## Out of Scope

- Story 011: the section's shape and round trip

---

## Files

- tests/unit/fishing_log_unc/fishing_log_unc_performance_test.gd
- production/qa/evidence/fishing-log-landing-time.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fishing_log_unc/fishing_log_unc_performance_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fishing-log-unc/story-011-log-save-section.md`
- Unlocks: None
