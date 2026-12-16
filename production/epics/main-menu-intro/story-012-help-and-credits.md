# Story 012: Help and Credits screens

> **Epic**: Main Menu & Intro
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/main-menu-intro.md` (rules 16, 17)
**Requirement**: `TR-main-menu-intro-001` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Accepted; with ADR-0005)
**ADR Decision Summary**: One project `Theme`, UI in root-viewport `CanvasLayer`s, the `ScreenBase` focus contract. Help reads current bindings and the last-used device from ADR-0005's settings file rather than storing them.
**ADR Version**: 2026-12-16 (ADR-0011); 2026-12-14 (ADR-0005)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (ADR-0011 knowledge risk)
**Engine Notes**: Help text goes through `tr()`; none stores a binding.

**Control Manifest Rules (this layer)**:
- Required: The HUD and Audio read `value(setting)` once in `setup()` and again on `setting_changed`; menus grab focus on their first item.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/main-menu-intro.md`, scoped to this story:*

- [ ] **AC-17:** Help on keyboard and mouse lists the current keyboard bindings and pad glyphs after the gamepad is used; `interact` rebound to F shows F; a shared help data file of 5 tips lists those 5 in file order, each with its `tr()` text and no stored binding. *The Weather Report half waits on Flip Phone & FishMail and is out of scope.*
- [ ] **AC-18:** Credits scrolls with `ui_down` and the mouse wheel, shows all three tribute names, and back returns to the title.

---

## Implementation Notes

*Derived from GDD rules 16 and 17:*

- Help follows binding changes through `setting_changed`.
- Tips live in a data file (ADR-0004); no literals in the screen.

---

## Out of Scope

- The Weather Report half of Help (Flip Phone & FishMail epic)
- Story 014: screenshots of both screens

---

## Files

- src/main_menu_intro/help_screen.gd
- src/main_menu_intro/credits_screen.gd
- data/main_menu_intro/help_tips.json
- tests/integration/main_menu_intro/main_menu_intro_help_credits_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: retained screenshots of Help (keyboard and pad) and Credits in `production/qa/evidence/main-menu-intro-help-credits-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/main-menu-intro/story-005-title-screen-flow.md`
- Unlocks: `production/epics/main-menu-intro/story-014-ui-scale-feel-and-evidence.md`
