# Story 008: Replace and Delete confirmation dialogs

> **Epic**: Main Menu & Intro
> **Status**: Blocked — BLOCKED: ADR-0012 is Proposed — accept it with `/architecture-decision accept ADR-0012` once decided; ADR-0011 is Proposed — accept it with `/architecture-decision accept ADR-0011` once decided
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/main-menu-intro.md` (rules 7, 15; Edge Cases)
**Requirement**: `TR-main-menu-intro-003` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0012: Save File Format, Atomic Write and Threading (Proposed; with ADR-0011, Proposed)
**ADR Decision Summary**: A slot has one save file and one backup, rotated in with renames to empty names only, so a delete touches both files and a locked file fails without removing the other. Dialog focus follows ADR-0011's `ScreenBase` contract.
**ADR Version**: 2026-12-16 (ADR-0012); 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0012 knowledge risk)
**Engine Notes**: ADR-0012: rename and delete behaviour on locked files is a verification item; fake the file layer in unit tests.

**Control Manifest Rules (this layer)**:
- Required: Menus grab focus on their first item.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/main-menu-intro.md`, scoped to this story:*

- [ ] **AC-7:** picking slot 1 holding Day 5 at North East shows "Replace Day 5 at North East?" with Cancel highlighted and Cancel leaves the slot and backup byte for byte unchanged; a Damaged slot reads "Replace this damaged save?" and a newer-version slot "Replace a save from a newer version?".
- [ ] **AC-16:** Delete then Cancel leaves the files unchanged; Delete then Delete removes the save and its backup; deleting the last used slot shows the title with Repack hidden and the highlight on New Sesh.
- [ ] **AC-27:** picking slot 3 whose file was deleted outside the game shows Save/Load's notice on the title; Delete with a locked backup shows "Couldn't delete that save." and removes neither file; a removable backup and a locked save shows the same notice and the slot stays used and loadable with no backup.

---

## Implementation Notes

*Derived from GDD rules 7 and 15:*

- Cancel is the default focus on both dialogs.
- Delete order and partial failure per rule 15; report the notice through story 006's line.

---

## Out of Scope

- Story 007: the list that opens the dialog
- Story 009: Start after Replace is chosen

---

## Files

- src/main_menu_intro/slot_dialogs.gd
- tests/unit/main_menu_intro/main_menu_intro_slot_dialogs_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/main_menu_intro/main_menu_intro_slot_dialogs_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/main-menu-intro/story-007-new-sesh-slot-list.md`
- Unlocks: `production/epics/main-menu-intro/story-009-start-new-game.md`
