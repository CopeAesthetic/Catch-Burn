# Story 007: Passive HUD: no calls into sources, no focus

> **Epic**: HUD & Catch Banner
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hud-catch-banner.md` (rules 1, 3)
**Requirement**: `TR-hud-catch-banner-001` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Accepted), with ADR-0005
**ADR Decision Summary**: The HUD and prompt are passive: Controls use `MOUSE_FILTER_IGNORE` and `FOCUS_NONE`; screens use a small `ScreenBase` focus contract over ADR-0005's pulses. The HUD only subscribes to the hub and calls nothing in a publisher.
**ADR Version**: 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: Godot 4.6 split mouse and keyboard/gamepad focus; verify both owners separately.

**Control Manifest Rules (this layer)**:
- Required: Menus grab focus on their first item; the HUD does not take focus.
- Guardrail: ≤ 0.5 ms CPU per frame (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/hud-catch-banner.md`, scoped to this story:*

- [ ] **AC-1:** with fakes recording every call into them, a scripted 60 s session raising every event in the Interactions table at least once records no call from the HUD and leaves every fake's state unchanged.
- [ ] **AC-3:** with the gauge, Chill Meter and a banner on screen, mouse clicks on each and then `fish` leave neither the mouse focus owner nor the keyboard / gamepad focus owner a HUD Control, and Reel-in Needle's fake receives the `fish` press.

---

## Implementation Notes

- Fakes use `@abstract` seams or explicit typed returns (4.7).

---

## Out of Scope

- Story 009: layout

---

## Files

- src/hud/hud.gd
- tests/integration/hud/hud_passive_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/hud/hud_passive_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hud-catch-banner/story-001-formatters-formulas-and-config.md`
- Unlocks: None
