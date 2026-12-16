# Story 009: Layout zones and UI scale

> **Epic**: HUD & Catch Banner
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hud-catch-banner.md` (rule 4, UI Requirements)
**Requirement**: `TR-hud-catch-banner-003` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Accepted), with ADR-0001
**ADR Decision Summary**: Every UI layer has a `UiFrame` root sized to the used rectangle and scaled by Settings & Input Formula 5; world-anchored UI maps through `RetroFrame.world_to_window`; one project `Theme`.
**ADR Version**: 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: 4.7 stretch defaults changed; ADR-0001 pins stretch `disabled` explicitly.

**Control Manifest Rules (this layer)**:
- Required: UI lives only in root-viewport `CanvasLayer`s above the upscale, inside the used rectangle.
- Guardrail: ≤ 0.5 ms CPU per frame (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/hud-catch-banner.md`, scoped to this story:*

- [ ] **AC-4:** with every element holding its longest string-table entry in every shipped language, the HUD at UI scale 150% at 1280×720 and 1280×800 and at 100% at 2560×1080 and 3840×1080 has no two zones' rectangles intersecting; the lower-band zone is no wider than `banner_max_width_frac` of the world rectangle and left of the centre-lower and bottom-centre zones; those three zones lie between 0.78 and 1.0 of the window height; the prompt band (0.55 to 0.75) and the saving-indicator corner are clear; every element lies inside the world's rectangle.

---

## Implementation Notes

- Waits on the UX spec for the zone rectangles; until then the vertical extents above are the check.
- A single AC at balanced granularity because the layout check is one fixture matrix.

---

## Out of Scope

- Story 011: screenshot evidence of the zones in use

---

## Files

- src/hud/hud_layout.gd
- tests/integration/hud/hud_layout_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/hud/hud_layout_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hud-catch-banner/story-007-passive-hud-and-focus.md`
- Unlocks: `story-010`, `story-011`
