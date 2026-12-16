# Story 007: New Sesh slot list and default highlight

> **Epic**: Main Menu & Intro
> **Status**: Blocked — BLOCKED: ADR-0012 is Proposed — accept it with `/architecture-decision accept ADR-0012` once decided; ADR-0011 is Proposed — accept it with `/architecture-decision accept ADR-0011` once decided
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/main-menu-intro.md` (rules 6, 7)
**Requirement**: `TR-main-menu-intro-003` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0012: Save File Format, Atomic Write and Threading (Proposed; with ADR-0011, Proposed)
**ADR Decision Summary**: Three slots plus one backup each, one checksummed canonical-JSON file per slot under a per-profile folder; slot summaries come from the header, and an unreadable head marks a slot Damaged. UI layers and the focus contract are ADR-0011's.
**ADR Version**: 2026-12-16 (ADR-0012); 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0012 knowledge risk; file I/O predates the cutoff)
**Engine Notes**: ADR-0012: threaded file writes and rename semantics are NOT SOURCEABLE locally; tests here fake Save/Load's summaries.

**Control Manifest Rules (this layer)**:
- Required: Menus grab focus on their first item.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/main-menu-intro.md`, scoped to this story:*

- [ ] **AC-6:** with all three slots empty, accepting New Sesh shows no list and requests Start for slot 1 that frame; with slots 1 and 3 used the rows are 1, 2, 3 with the highlight on 2; with all three used the highlight is on the slot saved longest ago, an unreadable save time counts as oldest and a tie goes to the lower number.
- [ ] **AC-29:** with the list open and slot 2 empty, a save file copied into slot 2 and then picked shows the Replace dialog and writes nothing until Replace is chosen; with all slots empty and a file copied into slot 1, accepting New Sesh opens the list instead of starting.

---

## Implementation Notes

*Derived from GDD rules 6 and 7:*

- Re-read the slot summaries when New Sesh is accepted and again when a slot is picked, so an outside copy is noticed.
- The dialog itself is story 008; here assert it is requested.

---

## Out of Scope

- Story 008: the Replace and Delete dialogs
- Story 009: Start once a slot is chosen

---

## Files

- src/main_menu_intro/new_sesh_list.gd
- tests/unit/main_menu_intro/main_menu_intro_new_sesh_list_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/main_menu_intro/main_menu_intro_new_sesh_list_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/main-menu-intro/story-004-title-items.md`
- Unlocks: `production/epics/main-menu-intro/story-008-replace-and-delete-dialogs.md`, `story-009-start-new-game.md`, `story-011-repack-list-and-load.md`
