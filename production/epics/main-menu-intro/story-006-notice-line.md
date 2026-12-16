# Story 006: Notice line and return to the title

> **Epic**: Main Menu & Intro
> **Status**: Blocked — BLOCKED: ADR-0011 is Proposed — accept it with `/architecture-decision accept ADR-0011` once decided; ADR-0013 is Proposed — accept it with `/architecture-decision accept ADR-0013` once decided; ADR-0012 is Proposed — accept it with `/architecture-decision accept ADR-0012` once decided
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/main-menu-intro.md` (rules 4, 21)
**Requirement**: `TR-main-menu-intro-001` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Proposed; with ADR-0013 and ADR-0012, both Proposed)
**ADR Decision Summary**: UI layers and the `ScreenBase` contract (ADR-0011). ADR-0013: a failed load keeps the old scene alive and the owner reports the failure, so the menu returns with the notice. ADR-0012: Save/Load reports save and delete failures as notices.
**ADR Version**: 2026-12-16 (ADR-0011); 2026-12-16 (ADR-0013); 2026-12-16 (ADR-0012)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (ADR-0011 and ADR-0013 knowledge risk)
**Engine Notes**: None beyond the ADRs' own verification items.

**Control Manifest Rules (this layer)**:
- Required: UI lives only in root-viewport `CanvasLayer`s above the upscale.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/main-menu-intro.md`, scoped to this story:*

- [ ] **AC-4:** a failed Repack shows "Couldn't load [area]. Your save is untouched." on the notice line on the first frame of Main Menu and accepting an item clears it; a notice from the Repack list shows on that list and clears on leaving; Save/Load, Scene Flow and Settings notices on one frame show two, in that order, dropping the Settings one; two Damaged slots picked in turn each show their own notice (the second replaces the first) even with two external notices showing.
- [ ] **AC-22:** after Turn & Burn from play the title shows with Repack highlighted and Repack's list starts on that slot; after a failed Start the highlight is on New Sesh and the message shows.

---

## Implementation Notes

*Derived from GDD rules 4 and 21:*

- A small notice queue with source priority; the screen reads it, never the other systems' internals.
- Return-to-menu arrives with a reason (failed Repack, failed Start, Turn & Burn) that sets the highlight.

---

## Out of Scope

- Story 009 and 010: raising the failure from Start
- Story 011: the Repack list's own rows

---

## Files

- src/main_menu_intro/notice_line.gd
- tests/unit/main_menu_intro/main_menu_intro_notice_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/main_menu_intro/main_menu_intro_notice_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/main-menu-intro/story-005-title-screen-flow.md`
- Unlocks: `production/epics/main-menu-intro/story-010-start-failure-and-abort.md`, `story-011-repack-list-and-load.md`
