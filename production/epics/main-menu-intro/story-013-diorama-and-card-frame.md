# Story 013: Title diorama light, Plate fallback and intro card framing

> **Epic**: Main Menu & Intro
> **Status**: Blocked — BLOCKED: ADR-0013 is Proposed — accept it with `/architecture-decision accept ADR-0013` once decided; ADR-0011 is Proposed — accept it with `/architecture-decision accept ADR-0011` once decided
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/main-menu-intro.md` (rule 5, Formula 3; Visual/Audio Requirements; Edge Cases)
**Requirement**: `TR-main-menu-intro-001` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0013: Background Loading (Proposed; with ADR-0011, Proposed; ADR-0001 Accepted)
**ADR Decision Summary**: ADR-0013 loads the menu diorama in the background with `ResourceLoader.load_threaded_request`; a failed load leaves the title on Plate. ADR-0011 lays UI inside the used rectangle. ADR-0001: one `DirectionalLight3D`, no shadows, world on `retro_land.gdshader`.
**ADR Version**: 2026-12-16 (ADR-0013); 2026-12-16 (ADR-0011); 2026-12-16 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (ADR-0013 and ADR-0011 knowledge risk)
**Engine Notes**: Capture at 1920x1080, 1280x800 and 3440x1440 per AC-34.

**Control Manifest Rules (this layer)**:
- Required: Every world mesh except the water plane uses one `ShaderMaterial` on `retro_land.gdshader`; UI maps through `RetroFrame.world_to_window`.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/main-menu-intro.md`, scoped to this story:*

- [ ] **AC-5:** with the default config the pinned hour is 21.0, the light key is North East's Sunset key, sun height is `sun_elev_min_deg`, `w_night` is 0 and the azimuth is `270° + pond_north_deg` (identical in two samples 60 s apart, direction not the moon's (0, 1, 0)); with `night_start_hour` 20.0 the pinned hour is 20.0; screenshots retained with the art director's sign-off.
- [ ] **AC-23:** when the diorama fails to load at Boot the title shows on Plate with no diorama and every item works.
- [ ] **AC-34:** at 1920x1080, 1280x800 and 3440x1440 each intro card shows whole in its 16:9 frame with Plate bars where the window is not 16:9 and the caption bar inside the frame; screenshots retained.

---

## Implementation Notes

*Derived from GDD rule 5, Formula 3 and Visual/Audio Requirements:*

- Light values are asserted in a unit check; the look is the screenshot.
- Plate is the fallback background for the title and for any card with no picture (story 002).

---

## Out of Scope

- Story 001: card timing
- Retro Rendering epic: the shader and the light rig

---

## Files

- src/main_menu_intro/title_diorama.gd
- src/main_menu_intro/intro_card_frame.gd
- tests/unit/main_menu_intro/main_menu_intro_diorama_light_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: retained screenshots and art director sign-off in `production/qa/evidence/main-menu-intro-diorama-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/main-menu-intro/story-005-title-screen-flow.md`
- Unlocks: `production/epics/main-menu-intro/story-014-ui-scale-feel-and-evidence.md`
