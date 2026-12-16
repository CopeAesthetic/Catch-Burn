# Story 008: Slots and the profile folder

> **Epic**: Save/Load (Repack)
> **Status**: Blocked — BLOCKED: ADR-0012 (save file format, atomic write and threading) is not written; slots and files are its decision. Run `/architecture-decision` for ADR-0012, accept it, then add it to this story's ADR fields.
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/save-load.md` (rules 1, 2 and 4; Edge Cases)
**Requirement**: `TR-save-load-002` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0012 (not written), wrapping ADR-0008's registry
**ADR Decision Summary**: ADR-0008: at the Vertical Slice the Save/Load module (ADR-0012) wraps `SaveRegistry` with slots, files and save moments; the registry interface does not change.
**ADR Version**: 2026-12-16 (ADR-0008); ADR-0012 unversioned (not written)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW for the registry; file APIs are ADR-0012's
**Engine Notes**: 4.4 changed `FileAccess.store_*` to return `bool` (ADR-0012's to handle).

**Control Manifest Rules (this layer)**:
- Required: none recorded yet (save files are not covered by the manifest until ADR-0012).
- Forbidden: Never write a save outside the Save/Load module.
- Guardrail: none until ADR-0012.

---

## Acceptance Criteria

*From GDD `design/gdd/save-load.md`, scoped to this story:*

- [ ] **AC-1:** with two Steam users on one machine, user A's save to slot 1 leaves user B's three slots empty and no file under B's folder changed.
- [ ] **AC-4:** a confirmed Delete removes the save and its backup; a cancelled Delete leaves both unchanged.
- [ ] **AC-27 / AC-29:** with the save folder deleted, all three slots show empty, Repack is hidden and nothing is created until the first save; with no signed-in Steam user, slots use the local "offline" folder and joining is unavailable.
- [ ] **AC-31:** New Sesh over a used slot removes the old save and backup once the first save is written.

---

## Implementation Notes

- GDD Open Question 2 (Steam Cloud and offline play) must be answered before this story.

---

## Out of Scope

- Main Menu & Intro epic: the slot screens (AC-3)

---

## Files

- src/save/save_load.gd
- tests/unit/save_load/save_load_slots_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/save_load/save_load_slots_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: ADR-0012 (not written); `production/epics/save-load/story-007-main-wiring.md`
- Unlocks: `story-009-save-moments.md`, `story-011-atomic-write-backup-checksum.md` (in `production/epics/save-load/`)
