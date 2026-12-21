# Story 014: Maximum UI scale, input response and UI evidence set

> **Epic**: Main Menu & Intro
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/main-menu-intro.md` (UI Requirements; Game Feel; Edge Cases)
**Requirement**: `TR-main-menu-intro-001` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Accepted)
**ADR Decision Summary**: Every UI layer has one `UiFrame` root that `RetroFrame` keeps sized to the used rectangle and scaled by Settings & Input Formula 5 (a logical canvas of `used_rect / s`); one project `Theme`; the `ScreenBase` focus contract.
**ADR Version**: 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (ADR-0011 knowledge risk: 4.7 stretch defaults)
**Engine Notes**: The 16.67 ms p99 check runs on min-spec hardware (platform decision 2026-12-14, P2).

**Control Manifest Rules (this layer)**:
- Required: UI scale is Settings & Input Formula 5's job; UI lives only in root-viewport `CanvasLayer`s above the upscale.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/main-menu-intro.md`, scoped to this story:*

- [ ] **AC-33:** at the maximum UI scale on a 1280x800 window, pressing `ui_down` through every title item scrolls the list and keeps the highlighted item fully on screen each time.
- [ ] **AC-28:** `ui_down` pressed on frame N moves the highlight on frame N (frame capture); the title on min-spec hardware holds a 99th-percentile frame time at or under 16.67 ms over 60 s.
- [ ] **AC-36:** with one used slot, screenshots are retained of the title (first launch and with a save), the New Sesh list, the Repack list, the Replace dialog, the Delete dialog, Help, Credits, the notice line with two notices and one intro card.

---

## Implementation Notes

*Derived from GDD UI Requirements and Game Feel:*

- Run last: it re-captures what stories 005-013 built.
- Frame-time capture on min-spec hardware needs the owner's device; record the machine in the evidence file.

---

## Out of Scope

- Stories 003-013: the screens themselves

---

## Files

- src/main_menu_intro/main_menu.tscn
- tests/integration/main_menu_intro/main_menu_intro_ui_scale_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: retained screenshots of each screen touched in `production/qa/evidence/main-menu-intro-ui-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/main-menu-intro/story-011-repack-list-and-load.md`, `story-012-help-and-credits.md`, `story-013-diorama-and-card-frame.md`
- Unlocks: None
