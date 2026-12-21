# Story 012: Brightness, 5-bit dither and the output functions (Formula 8)

> **Epic**: Retro Rendering
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rules 10, 11, 12, Formula 8)
**Requirement**: `TR-retro-rendering-001` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: `PostViewport` applies Brightness (a gain, before vibrance), sRGB encode and the 5-bit 4×4 Bayer dither on the integer internal pixel, so the pattern is fixed to the grid and never crawls with the camera. The CRT's line darkening is computed in linear light (story 013).
**ADR Version**: 2026-11-30 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: The dither offset uses the internal-pixel coordinate, not the window pixel; check the root viewport's nearest upscale does not shift it.

**Control Manifest Rules (this layer)**:
- Forbidden: Never put a world post effect at window resolution.
- Required: Dither is always on and is not a setting.
- Guardrail: post + upscale + CRT ≤ 1.0 ms GPU (story 015).

---

## Acceptance Criteria

*From GDD `design/gdd/retro-rendering.md`, scoped to this story:*

- [ ] **AC-23:** Brightness 1.2 on linear 0.9 clips to 1.0; Brightness is applied before vibrance (linear (0.95, 0.5, 0.2) at 1.2 has the same `Y` at `v` 1.0 and `v` 0, ± 1e-6); `e` 0.5 quantises only to 15/31 or 16/31 and a 4×4 block averages 15.5/31 (± 0.01); the 4×4 offsets `((B4 + 0.5) / 16 − 0.5)` sum to 0; `e` 0 and 1 stay 0 and 1.
- [ ] **AC-23:** CRT `line_dark` is 0.237 at scale 2.963, 0.32 at scale 4, caps at 0.4 with `m` 0.925 at scale 5.333, and at scale 1 and 0.5 every row is a line row with `line_dark` 0.08 and `m` 0.92; an encoded 0.5 pixel on a line row at scale 2.963 becomes 0.441 (± 0.002), not 0.381.
- [ ] **AC-24:** a flat gradient wall filling the frame, with the camera translating 5 internal pixels sideways, keeps the dither pattern at the same screen positions. Screenshot pair retained.

---

## Implementation Notes

- Pure `retro_output.gd` functions for Brightness, quantise and `line_dark`; the shaders mirror them.
- Brightness reads the setting through Settings & Input (0.8 to 1.2, default 1.0).

---

## Out of Scope

- Story 013: the CRT pass itself drawn over the UI (AC-25, AC-26)
- Story 010: vibrance

---

## Files

- src/retro_rendering/retro_output.gd
- src/retro_rendering/shaders/retro_post.gdshader
- tests/unit/retro_rendering/retro_rendering_output_functions_test.gd
- production/qa/evidence/retro-rendering-012-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/retro_rendering/retro_rendering_output_functions_test.gd` — must exist and pass
- Visual: AC-24 screenshot pair in `production/qa/evidence/retro-rendering-012-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/retro-rendering/story-010-vibrance.md`
- Unlocks: `production/epics/retro-rendering/story-013-crt-over-ui.md`
