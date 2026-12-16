# Story 003: Intro skip by holding interact, and the skip prompt

> **Epic**: Main Menu & Intro
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/main-menu-intro.md` (rules 8, 12)
**Requirement**: `TR-main-menu-intro-002` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Accepted; with ADR-0007 and ADR-0005)
**ADR Decision Summary**: UI sits in root-viewport `CanvasLayer`s, each with one `UiFrame` root sized to the used rectangle; screens follow a small `ScreenBase` focus contract over ADR-0005's input pulses. The intro is Start's skippable cover (ADR-0007); input contexts decide what a press does (ADR-0005).
**ADR Version**: 2026-12-16 (ADR-0011); 2026-12-16 (ADR-0007); 2026-12-14 (ADR-0005)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (ADR-0011 knowledge risk: 4.5 AccessKit, 4.6 dual focus, 4.7 stretch defaults)
**Engine Notes**: ADR-0011: 4.6 separate mouse and keyboard/gamepad focus; verify in the running editor.

**Control Manifest Rules (this layer)**:
- Required: UI lives only in root-viewport `CanvasLayer`s above the upscale, laid out inside the used rectangle.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/main-menu-intro.md`, scoped to this story:*

- [ ] **AC-11:** with the intro at 10 s, a fresh `interact` hold of 35 frames (0.583 s, stepped clock at 60 fps) does nothing and 36 frames (0.6 s) jumps to the last card's last frame and starts the fade; tapping `interact` or `ui_accept` advances no card; an A still held from picking the slot never skips; a second New Sesh plays the intro again; `menu` or `ui_cancel` from the Start request to Gameplay changes nothing.
- [ ] **AC-31:** with Start in the fade from the menu or in Hold, no skip prompt shows and a held `interact` does nothing; with the intro cards playing, the prompt shows.

---

## Implementation Notes

*Derived from GDD rules 8 and 12:*

- Count the hold in frames from a fresh press (a press already down when the intro starts does not count).
- The skip jumps to the end state; Scene Flow's fade then starts as in AC-10.
- The prompt is a UI node under story 014's theme; this story only asserts when it is visible.

---

## Out of Scope

- Story 001: timing
- Story 009: the Start flow around the intro
- Story 014: prompt styling and screenshots

---

## Files

- src/main_menu_intro/intro_skip.gd
- tests/unit/main_menu_intro/main_menu_intro_skip_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/main_menu_intro/main_menu_intro_skip_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/main-menu-intro/story-001-intro-card-timing.md`
- Unlocks: `production/epics/main-menu-intro/story-009-start-new-game.md`
