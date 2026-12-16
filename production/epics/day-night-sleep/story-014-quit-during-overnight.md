# Story 014: Quit during the overnight

> **Epic**: Day, Night & Sleep
> **Status**: Blocked — BLOCKED: AC-17 restarts the game and loads the last save from disk, and save files are ADR-0012's, which is not written (ADR-0008 keeps saves in memory at MVP). Run `/architecture-decision` for ADR-0012, accept it, then add it to this story's ADR fields.
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/day-night-sleep.md` (rule 8; Edge Cases: the game closed during the overnight)
**Requirement**: `TR-day-night-sleep-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership (with ADR-0012, not yet written)
**ADR Decision Summary**: ADR-0008 builds the section registry in memory at MVP; writing a save to disk and reading it back after a restart is ADR-0012's. A quit request during the overnight is queued (Save/Load rule 6): the handover finishes, the wake-up save is written, and the game exits without fading up.
**ADR Version**: 2026-12-16 (ADR-0008); ADR-0012 unversioned (not written)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW at MVP; files are ADR-0012's
**Engine Notes**: The quit arrives as `NOTIFICATION_WM_CLOSE_REQUEST` to `Main` with `auto_accept_quit = false` (ADR-0002).

**Control Manifest Rules (this layer)**:
- Required: Quit-time work lives in `teardown()`, called only by `Main.shutdown()`.
- Forbidden: Never put quit-time work in `_exit_tree`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/day-night-sleep.md`, scoped to this story:*

- [ ] **AC-17:** a quit request during the overnight, then a restart and loading the last save, gives the wake-up save of that overnight: `day_number` one higher, `time_of_day` at `sunrise_hour`, and steps 1–4 all applied, none half-applied. A request arriving before step 1 has started gives the same.

---

## Implementation Notes

- The queue and the exit after the save are Save/Load's (rule 6); this module only lets the handover finish and skips the fade up.

---

## Out of Scope

- Save/Load epic and ADR-0012: the save file, the queued quit

---

## Files

- tests/integration/day_night_sleep/day_night_sleep_quit_during_overnight_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/day_night_sleep/day_night_sleep_quit_during_overnight_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/day-night-sleep/story-007-overnight-handover.md`, `story-009-day-save-section.md`; ADR-0012 (not written) and the Save/Load save-file story
- Unlocks: None
