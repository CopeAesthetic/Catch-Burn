# Story 009: Start a new game: intro, set-up, first save and quit during the intro

> **Epic**: Main Menu & Intro
> **Status**: Blocked — BLOCKED: ADR-0013 is Proposed — accept it with `/architecture-decision accept ADR-0013` once decided; ADR-0012 is Proposed — accept it with `/architecture-decision accept ADR-0012` once decided
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/main-menu-intro.md` (rules 8, 9; Scene Flow & Loading rules 3, 12; Save/Load rules 2, 10)
**Requirement**: `TR-main-menu-intro-002` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0013: Background Loading (Proposed; with ADR-0012, Proposed, and ADR-0007, ADR-0008, Accepted)
**ADR Decision Summary**: ADR-0013 loads the home level in the background behind the cover and adds `on_area_ready`, `set_target` and an owner-reported failure to ADR-0007's transition contract; the old scene is freed only after the owner places and releases. ADR-0012: the first save is a write to `.tmp`, verified, then rotated in. ADR-0008: `new_game()` resets every section. ADR-0007: Start's context goes to Cutscene / Loading first.
**ADR Version**: 2026-12-16 (ADR-0013); 2026-12-16 (ADR-0012); 2026-12-16 (ADR-0007); 2026-12-16 (ADR-0008)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (ADR-0013: loading APIs unconfirmed on 4.7.2; two live scenes on min-spec unmeasured)
**Engine Notes**: ADR-0013: `ResourceLoader.load_threaded_request` behaviour on 4.7.2 is a verification item.

**Control Manifest Rules (this layer)**:
- Required: UI lives only in root-viewport `CanvasLayer`s above the upscale.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/main-menu-intro.md`, scoped to this story:*

- [ ] **AC-8:** picking empty slot 2 requests Start that frame with this system as owner in the Cutscene / Loading context; Hold runs the new game set-up, `place` at player slot 1's wake point, the first save, then `release()`; in Gameplay `day_number` is 1, `time_of_day` 6.0, the player is at the wake point and slot 2 holds Day 1; replacing slot 1 leaves its old save and backup gone after the first save.
- [ ] **AC-9:** when the first save fails `release()` is still called, "Couldn't save" shows once after the fade up and the replaced slot is unchanged.
- [ ] **AC-25:** a quit request during the intro of a New Sesh over slot 1 holding Day 5 exits the game and slot 1 still holds Day 5.

---

## Implementation Notes

*Derived from GDD rules 8-9:*

- Nothing is written before the first save; the old slot survives until it succeeds.
- Fake Scene Flow and Save/Load in the integration test with ADR-0007's registration seam.
- Failure paths (no entry point, late level failure) are story 010.

---

## Out of Scope

- Story 010: failure and abort paths
- Stories 001-003: intro timing, files and skip

---

## Files

- src/main_menu_intro/start_new_game.gd
- tests/integration/main_menu_intro/main_menu_intro_start_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/main_menu_intro/main_menu_intro_start_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/main-menu-intro/story-001-intro-card-timing.md`, `story-002-intro-file-checks.md`, `story-003-intro-skip-hold.md`, `story-007-new-sesh-slot-list.md`, `story-008-replace-and-delete-dialogs.md`
- Unlocks: `production/epics/main-menu-intro/story-010-start-failure-and-abort.md`
