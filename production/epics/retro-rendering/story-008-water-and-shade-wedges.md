# Story 008: Water shader and the shade wedges

> **Epic**: Retro Rendering
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Visual/Feel
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rules 5, 6, Formula 5)
**Requirement**: `TR-retro-rendering-005` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: The water plane uses `retro_water.gdshader` (`render_mode unshaded`), is in group `retro_no_tint`, and is never snapped, textured or tinted. Shade is drawn only by the water shader's in-shade test against a uniform wedge list (`wedges`, `wedge_count`) fed from Shade Sweet Spots' shapes; flat hard edges, no separate mesh, decal or stencil.
**ADR Version**: 2026-11-30 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: Verify the wedge data (uniform array or data texture) holds `max_casters` quads; verify AC-12 with the water-shader shade and off-axis fog at casting range (ADR-0001 conditions 3-4). Prototype evidence: `production/qa/evidence/retro-shade-2026-11-30/`.

**Control Manifest Rules (this layer)**:
- Required: The water plane uses `retro_water.gdshader`, is in group `retro_no_tint`; shade is drawn only by the water shader's in-shade test.
- Forbidden: No separate shade mesh, decal or stencil pass; do not rename `lit_water`, `shade_water`, `water_light`, `wedges`/`wedge_count`.
- Guardrail: post + upscale + CRT ≤ 1.0 ms GPU (story 015).

---

## Acceptance Criteria

*From GDD `design/gdd/retro-rendering.md`, scoped to this story:*

- [ ] **AC-12:** with a Shade fake giving one wedge spanning at least 14 internal rows, scripted captures at 06:00, 13:30 and 20:59 × Brightness 0.8 and 1.2 × CRT off/on × `vibrance` 0 and 1.0 at 1280×800 (24), plus the 6 CRT-on Brightness 0.8 captures at 1920×1080, give contrast `C` ≥ 3.0 between an 8×8 internal-pixel patch 3 px inside the wedge and an adjacent lit-water patch (luminance averaged in linear light). Screenshots and the table retained.
- [ ] **AC-13:** with the Shade fake giving no shapes at 21:30 (Night), water inside casting range varies by no more than 2 quantisation levels (dither only). Screenshot retained.
- [ ] **AC-14:** two overlapping wedges draw the overlap in the same colour as either wedge alone, and wedge pixels outside the water plane are not drawn.

---

## Implementation Notes

- Reuse the prototype's wedge shader (`prototypes/retro-shade-concept/`) as evidence only; do not import prototype code.
- Wedge world coordinates are the Shade Sweet Spots interface; use a fixed-wedge fake until that epic lands.

---

## Out of Scope

- Story 009: the load-time shade-gap check tool over every region's profile
- Story 014: tint (never applies to water or shade)

---

## Files

- src/retro_rendering/shaders/retro_water.gdshader
- src/retro_rendering/retro_frame.gd
- tests/unit/retro_rendering/retro_rendering_wedge_overlap_test.gd
- production/qa/evidence/retro-rendering-008-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: `production/qa/evidence/retro-rendering-008-evidence.md` — screenshots, the contrast table and lead sign-off
- Logic: `tests/unit/retro_rendering/retro_rendering_wedge_overlap_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/retro-rendering/story-002-frame-chain-and-upscale.md`, `story-003-sun-and-light-keys.md`
- Unlocks: `production/epics/retro-rendering/story-009-shade-gap-check.md`
