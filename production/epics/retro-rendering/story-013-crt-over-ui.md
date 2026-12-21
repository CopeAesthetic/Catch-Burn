# Story 013: CRT filter over world and UI, and Brightness behind Settings

> **Epic**: Retro Rendering
> **Status**: Ready
> **Layer**: Foundation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rule 12, UI Requirements)
**Requirement**: `TR-retro-rendering-001` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: The CRT is the topmost `CanvasLayer` (layer 110, `UILayers.CRT`); it reads the finished frame, UI included, darkens in linear light (decode, scale, encode) and computes its line rows from `RetroGrid.used_rect` and `scale`, not the window height. The darkening is capped so HUD text stays readable.
**ADR Version**: 2026-11-30 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: Relies on `hint_screen_texture` seeing every lower layer (verified in story 002); a fade to black must not show lighter lines.

**Control Manifest Rules (this layer)**:
- Required: The CRT is the topmost `CanvasLayer` (`UILayers.CRT`, 110) and darkens in linear light; line rows come from `used_rect` and `scale`.
- Guardrail: post + upscale + CRT ≤ 1.0 ms GPU (story 015).

---

## Acceptance Criteria

*From GDD `design/gdd/retro-rendering.md`, scoped to this story:*

- [ ] **AC-25:** with CRT on at 1280×800, scanlines cross both world and HUD; a Label Cream stroke on a scanline row keeps at least 4.5:1 contrast against the Plate beside it (8.7:1 expected at `crt_line_max` 0.4); a fade to black shows no lighter lines. Screenshots and measured values retained.
- [ ] **AC-26:** with Settings opened from gameplay, Brightness moving from 1.0 to 0.8 darkens the world behind the panel on the next frame and leaves the panel unchanged. Screenshot pair retained.

---

## Implementation Notes

- Fake HUD plate and a fake Settings panel layer until those epics land.
- Settings & Input owns the CRT and Brightness toggles; this story reads them on `setting_changed`.

---

## Out of Scope

- Story 012: the `line_dark` function values (AC-23)

---

## Files

- src/retro_rendering/shaders/retro_crt.gdshader
- src/retro_rendering/retro_frame.gd
- production/qa/evidence/retro-rendering-013-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: `production/qa/evidence/retro-rendering-013-evidence.md` — retained screenshots and measured contrast values

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/retro-rendering/story-002-frame-chain-and-upscale.md`, `story-012-brightness-and-dither.md`
- Unlocks: `production/epics/retro-rendering/story-015-performance-check.md`
