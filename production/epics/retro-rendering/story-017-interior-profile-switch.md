# Story 017: Interior light-profile switch at the zone boundary

> **Epic**: Retro Rendering
> **Status**: Ready — unblocked 2026-12-16: ADR-0010 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Foundation
> **Type**: Visual/Feel
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rule 13)
**Requirement**: `TR-retro-rendering-009` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0010: Interior light-profile switch (Accepted), with ADR-0009 (Accepted) and ADR-0001
**ADR Decision Summary**: `RetroFrame` holds one `Environment` per profile. On the frame a pure point-in-box test moves the player's `aim_ray` origin into or out of an `InteriorZone`, it swaps the `WorldEnvironment`'s environment, shows or hides the sun and hands `LocalLights` the zone's `LightSet`. Window panes take the outdoor horizon colour through the existing tint; a pass-through door is a closed dark slab, so the camera sees black, not the wrong side.
**ADR Version**: 2026-12-16 (ADR-0010)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: The engine reference is silent on environment swaps and light cull masks under `vertex_lighting`; verify no one-frame flash on the swap.

**Control Manifest Rules (this layer)**:
- Required: Areas read facts only through `AreaRoot` typed exports; zone data lives on the area contract (ADR-0007).
- Guardrail: post + upscale + CRT ≤ 1.0 ms GPU (story 015).

---

## Acceptance Criteria

*From GDD `design/gdd/retro-rendering.md`, scoped to this story:*

- [ ] **AC-27:** the shack interior captured from the same spot at 13:00 and 23:00 is identical except the window, which shows the Day and Night sky colours, with no fog. Screenshots retained.
- [ ] **AC-32:** walking bed to dock and back at 23:00, the frame uses the Interior profile while the `aim_ray` origin is inside the shack's zone and the Outdoor profile from the first frame outside, with no load, fade or blend; standing still in the doorway for 5 s does not change the profile; on the dock the shack's outside wall receives no interior light. A per-frame log shows the profile changing on the same frame as the zone and never otherwise. Screenshots from both sides and the log retained.

---

## Implementation Notes

- Pure `zone_for_point(point, zones)`; unit-test it plus the log format alongside the visual evidence.
- Needs the home area's `InteriorZone` and window nodes from the areas work.

---

## Out of Scope

- Story 016: the cap and selection of local lights

---

## Files

- src/retro_rendering/retro_frame.gd
- src/retro_rendering/retro_interior_zone.gd
- production/qa/evidence/retro-rendering-017-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: `production/qa/evidence/retro-rendering-017-evidence.md` — screenshots, the frame log and lead sign-off

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/retro-rendering/story-016-local-lights.md`, `story-004-time-of-day-look.md`
- Unlocks: None
