# Story 023: Settings screen: tabs, rows, ways in, back and close

> **Epic**: Settings & Input
> **Status**: Blocked — BLOCKED: ADR-0011 (HUD and UI layer: CanvasLayer stack, theme, UI scale Formula 5, focus handling) is not written. Run `/architecture-decision` for ADR-0011, accept it, then add it to this story's ADR fields (`/create-stories` never rewrites an existing story). The screen's look also waits on `/ux-design` for Settings (GDD Open Question 3).
> **Layer**: Foundation
> **Type**: UI
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rules 8, 18, 19; Edge Cases: Display)
**Requirement**: `TR-settings-input-004` (the screens part, which the epic routes to ADR-0011)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI layer (not yet written); ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: ADR-0005: menus call `grab_focus()` on their first item when they open (4.6 dual focus) and are tested with both keyboard/gamepad focus and mouse hover; navigation arrives as Settings & Input's `ui_*` pulses. Layering, theme and scaling are ADR-0011's.
**ADR Version**: 2026-12-14 (ADR-0005); ADR-0011 unversioned (not written)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH — 4.6 dual focus; 4.7 `RichTextLabel` image size properties
**Engine Notes**: Under 4.6 dual focus, mouse hover does not move keyboard/gamepad focus; test both paths. No UI is drawn inside a SubViewport of the retro chain (ADR-0001).

**Control Manifest Rules (this layer)**:
- Required: Menus call `grab_focus()` on their first item when they open; test both keyboard/gamepad focus and mouse hover.
- Forbidden: Never draw UI inside any SubViewport of the chain; never use a `CanvasLayer` with `layer` ≥ 100 except the cover and the CRT.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md`, scoped to this story:*

- [ ] **AC-12:** with no settings file, Settings opens with four tabs (Audio, Graphics, Controls, Accessibility) containing every rule 8 row at its default (one screenshot per tab retained).
- [ ] **AC-11:** from the main menu the settings icon opens Settings on the Audio tab, and `menu` returns to the main menu. **AC-53 (Settings part):** with Settings opened from the title, `ui_cancel` at its first page shows the main menu (screenshots retained).
- [ ] **AC-44:** at 1280×800 and UI scale 1.5, the Controls tab's frame fills the window, its rows draw at 1.5×, and `ui_down` to the last row (Rebind controls) scrolls it into view with nothing clipped (screenshots of the top and the last row); a scripted check finds no scaled panel scene authored wider than 853 px or taller than 480 px.
- [ ] **AC-60 (dialog part):** a display change shows "Keep these settings? Reverting in 10…" with Keep and Revert, the highlight on Revert, and `menu` / `ui_cancel` choosing Revert (screenshot retained).

---

## Implementation Notes

- The screen calls the logic built in stories 011, 014 and 020; it holds no settings state of its own.
- Opening from play (the phone's Menu → Tackle-box — Options, AC-10) waits on Flip Phone & FishMail, which has no epic yet.
- Screenshots go in `production/qa/evidence/`.

---

## Out of Scope

- Story 024: the rebinding list
- Flip Phone & FishMail (no epic yet): AC-10, AC-39, the phone steps of AC-53

---

## Files

- src/settings_input/ui/settings_screen.tscn
- src/settings_input/ui/settings_screen.gd
- tests/integration/settings_input/settings_screen_panel_size_test.gd
- production/qa/evidence/settings-screen-*.png

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: a retained screenshot of each screen touched, in `production/qa/evidence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: ADR-0011 (not written); `production/epics/settings-input/story-008-menu-navigation-pulses.md`, `story-020-display-settings-and-countdown.md`
- Unlocks: `production/epics/settings-input/story-024-rebinding-screen.md`
