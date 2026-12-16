# Story 011: YAK LOCKED blur state and kernel (Formula 6)

> **Epic**: Retro Rendering
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rules 7, 17, Formula 6, States and Transitions)
**Requirement**: `TR-retro-rendering-006` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: The blur is a separable two-pass blur in linear light at internal resolution: `BlurViewport` does the horizontal pass and is not rendered while σ = 0; `PostViewport` does the vertical pass. `yak_blur_taps` (8, fallback 4) is the first step of the performance fallback.
**ADR Version**: 2026-11-30 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: Disabling the blur viewport's update mode while σ = 0 is part of ADR-0001's cost budget; verify the post shader then reads the world texture directly.

**Control Manifest Rules (this layer)**:
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: post + upscale + CRT ≤ 1.0 ms GPU (story 015).

---

## Acceptance Criteria

*From GDD `design/gdd/retro-rendering.md`, scoped to this story:*

- [ ] **AC-17:** `yak_blur` on reaches σ 1 at 1.0 s; off at σ 0.5 falls to 0 in 1.0 s; on again at σ 0.25 rises from 0.25.
- [ ] **AC-17:** at `yak_blur_taps` 8 and 4 each pass's weights sum to 1 (± 1e-6), offsets are symmetric about 0 with the outermost at ± `blur_radius_px × (taps − 1) / taps`, and a flat-colour frame comes out unchanged.

---

## Implementation Notes

- Pure `YakBlur` state machine (`tick(dt, on)`) and `kernel(taps, radius)` functions; shader mirrors them.
- The blur applies to the local player's world only; `yak_blur` is a settable fake until Chill Meter & Smoking lands.

---

## Out of Scope

- Story 010: vibrance
- Story 015: choosing the 4-tap fallback from a profile result

---

## Files

- src/retro_rendering/retro_yak_blur.gd
- src/retro_rendering/shaders/retro_blur.gdshader
- tests/unit/retro_rendering/retro_rendering_yak_blur_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/retro_rendering/retro_rendering_yak_blur_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/retro-rendering/story-010-vibrance.md`
- Unlocks: `production/epics/retro-rendering/story-015-performance-check.md`
