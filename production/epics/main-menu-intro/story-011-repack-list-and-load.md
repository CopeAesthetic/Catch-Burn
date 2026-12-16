# Story 011: Repack list and loading a save

> **Epic**: Main Menu & Intro
> **Status**: Blocked — BLOCKED: ADR-0013 is Proposed — accept it with `/architecture-decision accept ADR-0013` once decided; ADR-0012 is Proposed — accept it with `/architecture-decision accept ADR-0012` once decided; ADR-0011 is Proposed — accept it with `/architecture-decision accept ADR-0011` once decided
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/main-menu-intro.md` (rules 13, 14)
**Requirement**: `TR-main-menu-intro-003` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0013: Background Loading (Proposed; with ADR-0012 and ADR-0011, both Proposed)
**ADR Decision Summary**: ADR-0013 adds `set_target` for Repack so the loading card names the saved area before the level is known. ADR-0012 supplies slot summaries and the Damaged and newer-version states. ADR-0011 fixes layers, theme and focus contract.
**ADR Version**: 2026-12-16 (ADR-0013); 2026-12-16 (ADR-0012); 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (ADR-0013 and ADR-0011 knowledge risk)
**Engine Notes**: 4.6 dual focus applies to the list rows.

**Control Manifest Rules (this layer)**:
- Required: Menus grab focus on their first item; UI lives only in root-viewport `CanvasLayer`s.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/main-menu-intro.md`, scoped to this story:*

- [ ] **AC-14:** with slots 1 and 3 used and 3 most recent, Repack lists 1 then 3 with the highlight on 3 and each row's summary; with 2's save time unreadable the highlight is on 3, with both unreadable on 2; picking a Damaged slot starts no transition and shows "This save is damaged. Start a New Sesh in its slot or delete it."; screenshot retained.
- [ ] **AC-15:** picking slot 3 requests a Repack with Save/Load as owner, draws no intro frame, and the loading card names slot 3's area.

---

## Implementation Notes

*Derived from GDD rules 13 and 14:*

- Most recent save time wins the highlight; unreadable counts as oldest.
- Repack is Save/Load's request; this screen only picks the slot.

---

## Out of Scope

- Story 006: the notice line
- Story 008: Delete from the list

---

## Files

- src/main_menu_intro/repack_list.gd
- src/main_menu_intro/repack_list.tscn
- tests/integration/main_menu_intro/main_menu_intro_repack_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: retained screenshot of the Repack list in `production/qa/evidence/main-menu-intro-repack-evidence.md`
- Integration: `tests/integration/main_menu_intro/main_menu_intro_repack_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/main-menu-intro/story-007-new-sesh-slot-list.md`, `story-006-notice-line.md`
- Unlocks: `production/epics/main-menu-intro/story-014-ui-scale-feel-and-evidence.md`
