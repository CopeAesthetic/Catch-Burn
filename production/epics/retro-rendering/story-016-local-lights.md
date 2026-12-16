# Story 016: Per-vertex local lights and the cap

> **Epic**: Retro Rendering
> **Status**: Ready — unblocked 2026-12-16: ADR-0009 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rules 3, 17)
**Requirement**: `TR-retro-rendering-010` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0009: Per-vertex local lights (Accepted), with ADR-0001
**ADR Decision Summary**: Every local light is a shadowless, specular-free `OmniLight3D` listed in exactly one `LightSet`. `RetroFrame` holds one `LocalLights` component that each frame shows only the active set's lights passing a pure, unit-tested selection (in view, nearest first, at most the cap). The cap comes from a per-export-preset fallback level in the render data (4, fallback 2), never from a player setting.
**ADR Version**: 2026-12-16 (ADR-0009)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: The engine reference is silent on local light limits under Forward+; the prototype honoured one omni per vertex. Verify the cap on real hardware.

**Control Manifest Rules (this layer)**:
- Required: No light casts shadows or specular; every world mesh uses `retro_land.gdshader`.
- Guardrail: post + upscale + CRT ≤ 1.0 ms GPU (story 015).

---

## Acceptance Criteria

*GDD rules 3 and 17 name this requirement but the GDD has no numbered AC for the selection; criteria below are derived from them:*

- [ ] Selection returns at most `max_local_lights` (4) lights from the active set, nearest first and in view; with the Deck fallback level it returns at most 2.
- [ ] A light listed in no `LightSet`, in two sets, or with shadow or specular on is refused by the scan, which lists every resource it checked (extends story 006's AC-3 scan).
- [ ] A profile with more than 4 local lights fails the scan.

---

## Implementation Notes

- Pure `select_lights(lights, camera, cap)` in `retro_local_lights.gd`.
- Interior profiles use the same component (story 017).

---

## Out of Scope

- Story 017: switching the active set at a zone boundary
- Story 015: choosing when to apply the 2-light fallback

---

## Files

- src/retro_rendering/retro_local_lights.gd
- tests/unit/retro_rendering/retro_rendering_local_lights_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/retro_rendering/retro_rendering_local_lights_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/retro-rendering/story-006-land-shader-and-project-scan.md`
- Unlocks: `production/epics/retro-rendering/story-017-interior-profile-switch.md`
