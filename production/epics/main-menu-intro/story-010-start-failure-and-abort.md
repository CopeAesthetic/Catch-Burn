# Story 010: Start failure: late level failure and a missing entry point

> **Epic**: Main Menu & Intro
> **Status**: Blocked — BLOCKED: ADR-0013 is Proposed — accept it with `/architecture-decision accept ADR-0013` once decided; ADR-0012 is Proposed — accept it with `/architecture-decision accept ADR-0012` once decided
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/main-menu-intro.md` (rule 9; Scene Flow & Loading rule 14)
**Requirement**: `TR-main-menu-intro-002` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0013: Background Loading (Proposed; with ADR-0012, Proposed)
**ADR Decision Summary**: A `hold_cap_s` failure keeps the old scene alive and the owner reports the failure; the old scene is freed only after the owner places and releases. A failed Start discards the in-memory new game and writes nothing (ADR-0012 save moments).
**ADR Version**: 2026-12-16 (ADR-0013); 2026-12-16 (ADR-0012)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (ADR-0013 knowledge risk)
**Engine Notes**: ADR-0013: two live scenes on min-spec hardware is unmeasured (QQ-04).

**Control Manifest Rules (this layer)**:
- Required: UI lives only in root-viewport `CanvasLayer`s above the upscale.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/main-menu-intro.md`, scoped to this story:*

- [ ] **AC-26:** a home level failing 5 s into a 43.5 s intro lets the intro play to its end or a skip, then the menu shows the message with the slot unchanged.
- [ ] **AC-30:** with a home level with no new-game entry point, the intro still plays or is skipped, nothing is written, `release()` is not called, the in-memory new game is discarded (Save/Load reports No Save Loaded and a quit request exits with no save written) and the menu returns with "Couldn't load [area]. Your save is untouched.", the highlight on New Sesh.

---

## Implementation Notes

*Derived from GDD rule 9:*

- The failure is held until the intro ends so the cards are never cut short.
- Reuse story 006's notice line for the message and highlight.

---

## Out of Scope

- Story 009: the success path
- Story 011: Repack failure

---

## Files

- src/main_menu_intro/start_new_game.gd
- tests/integration/main_menu_intro/main_menu_intro_start_failure_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/main_menu_intro/main_menu_intro_start_failure_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/main-menu-intro/story-009-start-new-game.md`, `story-006-notice-line.md`
- Unlocks: None
