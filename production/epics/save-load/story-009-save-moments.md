# Story 009: Save moments: wake-up, Turn & Burn, close request

> **Epic**: Save/Load (Repack)
> **Status**: Blocked — BLOCKED: ADR-0012 (save file format, atomic write and threading) is not written. Run `/architecture-decision` for ADR-0012, accept it, then add it to this story's ADR fields.
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/save-load.md` (rules 5 and 7)
**Requirement**: `TR-save-load-003` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0012 (not written), with ADR-0008 for the snapshot and ADR-0007 for back to the menu
**ADR Decision Summary**: ADR-0008 gives the snapshot; ADR-0007 gives Save/Load `register_transitions` for back to the menu. When and how a file is written is ADR-0012's. Saves happen only at wake-up (between overnight steps 4 and 5), Turn & Burn and a quit request.
**ADR Version**: 2026-12-16 (ADR-0008, ADR-0007); ADR-0012 unversioned (not written)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW for the registry; file APIs are ADR-0012's
**Engine Notes**: The close request arrives as `NOTIFICATION_WM_CLOSE_REQUEST` to `Main` with `auto_accept_quit = false` (ADR-0002).

**Control Manifest Rules (this layer)**:
- Required: Quit-time work lives in `teardown()`, called only by `Main.shutdown()`.
- Forbidden: Never save position, held actions, open menus or catches in progress.
- Guardrail: none until ADR-0012.

---

## Acceptance Criteria

*From GDD `design/gdd/save-load.md`, scoped to this story:*

- [ ] **AC-5:** at the end of day 3's overnight exactly one save is written, holding `day_number` 4 and `time_of_day` 6.0, after `day_started` handlers and before the fade up; an hour of play with no Turn & Burn writes nothing more.
- [ ] **AC-6:** Turn & Burn at 14:30 writes a save holding 14.5 and shows the menu; loading it puts the player in the saved area's shack at 14:30, kayak at the dock.
- [ ] **AC-7:** a window close request at 10:00 writes a save holding 10.0 before the process exits.
- [ ] **AC-9:** a Turn & Burn with a fake catch in progress saves no fish from it; one in Midnight Grace saves 24.0 and loading it starts the overnight at once.

---

## Implementation Notes

- The wake-up save is called by Day, Night & Sleep's overnight (its story 007, through an injected Callable at MVP).
- AC-6's non-home pond case waits on Pond & Area Travel.

---

## Out of Scope

- Story 010: the quit queue
- Scene Flow story 017: back to the menu

---

## Files

- src/save/save_load.gd
- tests/integration/save_load/save_load_save_moments_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/save_load/save_load_save_moments_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: ADR-0012 (not written); `production/epics/save-load/story-008-slots-and-profile-folder.md`; `production/epics/day-night-sleep/story-007-overnight-handover.md`
- Unlocks: `production/epics/save-load/story-010-quit-queue.md`; `production/epics/day-night-sleep/story-014-quit-during-overnight.md`
