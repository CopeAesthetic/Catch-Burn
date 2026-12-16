# Story 006: Land shader colour fidelity, textures and the project-settings scan

> **Epic**: Retro Rendering
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rules 3, 9)
**Requirement**: `TR-retro-rendering-003` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: Every world mesh except the water plane uses one `ShaderMaterial` on `retro_land.gdshader` (`render_mode vertex_lighting, specular_disabled`; snap, affine UVs, `filter_nearest_mipmap`, instance uniforms `tint_colour` and `tint_w`). Shadows, glow, auto-exposure, SSAO/SSR/SSIL, MSAA/FXAA/SMAA/TAA and HDR output are pinned off.
**ADR Version**: 2026-11-30 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: Glow moved in 4.6 and the 4.7 stretch defaults changed; this story pins glow off and stretch `disabled` explicitly. `display/window/hdr/request_hdr_output` stays false.

**Control Manifest Rules (this layer)**:
- Required: Every world mesh except the water plane uses one `ShaderMaterial` on `retro_land.gdshader`; the asset import pipeline replaces imported materials.
- Forbidden: Never put `StandardMaterial3D`, `ORMMaterial3D` or a per-pixel spatial shader on world geometry.
- Guardrail: post + upscale + CRT ≤ 1.0 ms GPU (story 015).

---

## Acceptance Criteria

*From GDD `design/gdd/retro-rendering.md`, scoped to this story:*

- [ ] **AC-2:** a test scene of unlit cards in each of the 7 world palette colours, rendered at Brightness 1.0, `vibrance` 0, dither off through a debug switch, reads back within 1/255 of its hex on every channel.
- [ ] **AC-3:** a scan of project settings and every light and environment resource finds real-time shadows, glow, auto-exposure, SSAO, SSR, SSIL, MSAA, FXAA, SMAA, TAA and HDR output off, and lists every resource it checked. (The local-light profile clauses are added by story 016.)
- [ ] **AC-22:** a scan of every world texture's import settings finds nearest filtering (mipmaps nearest between levels if enabled) and 64–256 px on the longest side, and lists each file.

---

## Implementation Notes

- Scan scripts under `tools/ci/` run in CI; AC-2 readback is a headless-capable test using a debug switch for dither.
- `retro_land.gdshader` here carries lighting, colour and nearest sampling; snap is story 007, tint is story 014.

---

## Out of Scope

- Story 007: vertex snap and wobble
- Story 014: per-object tint
- Story 016: local-light profile assignment and the cap

---

## Files

- src/retro_rendering/shaders/retro_land.gdshader
- tools/ci/retro_rendering_scan.gd
- tests/unit/retro_rendering/retro_rendering_palette_readback_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/retro_rendering/retro_rendering_palette_readback_test.gd` — must exist and pass; scan output retained in `production/qa/evidence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/retro-rendering/story-002-frame-chain-and-upscale.md`
- Unlocks: `story-007`, `story-014`, `story-016`
