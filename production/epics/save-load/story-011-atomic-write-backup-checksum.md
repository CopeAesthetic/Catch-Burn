# Story 011: Never half-written: atomic write, backup, checksum

> **Epic**: Save/Load (Repack)
> **Status**: Blocked — BLOCKED: ADR-0012 (save file format, atomic write and threading) is not written; GDD Open Question 4 (format, checksum, write off the main thread) is its question. Run `/architecture-decision` for ADR-0012, accept it, then add it to this story's ADR fields.
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/save-load.md` (rules 10 and 11)
**Requirement**: `TR-save-load-004` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0012 (not written), with ADR-0008 for `restore`
**ADR Decision Summary**: ADR-0008: a failed `restore` makes the caller discard the session; at the Vertical Slice the caller tries the backup, else the slot is Damaged and the game returns to the menu. The write method, checksum and backup promotion are ADR-0012's.
**ADR Version**: 2026-12-16 (ADR-0008); ADR-0012 unversioned (not written)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW for the registry; file APIs are ADR-0012's
**Engine Notes**: 4.4 changed `FileAccess.store_*` to return `bool`.

**Control Manifest Rules (this layer)**:
- Required: none recorded yet (save files are not covered until ADR-0012).
- Forbidden: Never leave a half-written save.
- Guardrail: write ≤ 1 s, no frame > 16.67 ms (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/save-load.md`, scoped to this story:*

- [ ] **AC-12:** with the save folder read-only, Turn & Burn leaves the save and backup unchanged and "Couldn't save" offers Try again and Quit without saving; Try again after the folder is writable succeeds; at a wake-up the notice shows once and play continues.
- [ ] **AC-13:** a write interrupted halfway (test hook) leaves the old save loading intact and the partial file deleted on restart.
- [ ] **AC-14:** a save with one byte changed loads the backup with "Loaded the backup from Day N", and the backup is copied over the damaged file only at `transition_finished`; with both files changed the slot is Damaged and only New Sesh can overwrite it.
- [ ] **AC-15 (file parts):** a save at file format 1 loads under format 2 through its upgrade; an upgrade that throws, or a section that doesn't parse, in a file that passes its checksum is handled as AC-14.

---

## Implementation Notes

- The section-level parts of AC-15 are story 004.

---

## Out of Scope

- Story 004: section upgrades in memory
- Scene Flow story 016: the Repack transition

---

## Files

- src/save/save_load.gd
- tests/unit/save_load/save_load_atomic_write_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/save_load/save_load_atomic_write_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: ADR-0012 (not written); `production/epics/save-load/story-004-restore-upgrades-and-refusals.md`, `story-008-slots-and-profile-folder.md`
- Unlocks: `production/epics/save-load/story-013-save-write-performance.md`
