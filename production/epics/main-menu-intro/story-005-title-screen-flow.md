# Story 005: Title launch fade, input context, back behaviour and Settings icon

> **Epic**: Main Menu & Intro
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/main-menu-intro.md` (rules 1, 3, 20; Settings & Input rule 19)
**Requirement**: `TR-main-menu-intro-001` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Accepted; with ADR-0005)
**ADR Decision Summary**: UI sits in root-viewport `CanvasLayer`s with one `UiFrame` root per layer; screens follow a `ScreenBase` focus contract over ADR-0005's pulses; the menu input context and the Settings screen are ADR-0005's.
**ADR Version**: 2026-12-16 (ADR-0011); 2026-12-14 (ADR-0005)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (ADR-0011 knowledge risk: 4.5 AccessKit, 4.6 dual focus, 4.7 stretch defaults)
**Engine Notes**: 4.6 keeps mouse and keyboard/gamepad focus separate: a click acts on the hovered item, `ui_accept` on the focused one.

**Control Manifest Rules (this layer)**:
- Required: UI lives only in root-viewport `CanvasLayer`s above the upscale; menus grab focus on their first item.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/main-menu-intro.md`, scoped to this story:*

- [ ] **AC-1:** at launch the screen is black until the menu scene has loaded, then fades up over `cover_fade_s`; input during the fade does nothing, the context is Cutscene / Loading with the cursor hidden, and it becomes Main Menu on the frame the fade completes.
- [ ] **AC-3:** at the title's top level `menu` and `ui_cancel` change nothing; `ui_cancel` closes Help; with each device alone the player can open and leave every item's screen, accept and cancel both dialogs and press Delete; with the mouse on one item and focus on another, a click acts on the hovered item and `ui_accept` on the focused one.
- [ ] **AC-21:** choosing the settings icon opens Settings on Audio and `menu` returns to the title (Settings & Input AC-11).

---

## Implementation Notes

*Derived from GDD rules 1, 3 and 20:*

- The fade belongs to Scene Flow's launch cover; this screen only reports ready and switches context on the completion frame.
- Per-device walk-through of every screen finishes once stories 007, 008, 011 and 012 exist; keep it as a manual playtest checklist here.

---

## Out of Scope

- Story 004: the item list
- Stories 007, 008, 011, 012: the screens behind the items
- Settings & Input epic: the Settings screen itself

---

## Files

- src/main_menu_intro/main_menu.gd
- src/main_menu_intro/main_menu.tscn
- tests/integration/main_menu_intro/main_menu_intro_title_flow_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: retained screenshot of the title at launch and mid-fade in `production/qa/evidence/main-menu-intro-title-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/main-menu-intro/story-004-title-items.md`
- Unlocks: `production/epics/main-menu-intro/story-006-notice-line.md`, `story-012-help-and-credits.md`, `story-013-diorama-and-card-frame.md`
