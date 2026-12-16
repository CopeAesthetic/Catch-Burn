# Story 001: Internal resolution (RetroGrid, Formula 1)

> **Epic**: Retro Rendering
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rule 2, Formula 1)
**Requirement**: `TR-retro-rendering-002` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: The frame is an explicit SubViewport chain owned by `RetroFrame`; `RetroGrid` computes the world's W_int × 270 grid, the scale and the used rectangle from the window with integer arithmetic, so every later pass and the UI layout share one grid.
**ADR Version**: 2026-11-30 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the pure computation is LOW
**Engine Notes**: None for this story; the pure function has no engine calls.

**Control Manifest Rules (this layer)**:
- Required: Never put a world post effect at window resolution; every pass runs on the W_int × 270 grid.
- Required: Pure functions that content or other modules call take their inputs as parameters (no singletons).
- Guardrail: post + upscale + CRT together ≤ 1.0 ms GPU (story 015).

---

## Acceptance Criteria

*From GDD `design/gdd/retro-rendering.md`, scoped to this story:*

- [ ] **AC-4:** windows of 1920×1080, 1280×800, 1024×768, 3440×1440, 3840×1080 and 1280×1024 give 480×270 (scale 4.0), 432×270 (2.963), 360×270, 646×270 (`scale_x` 5.325, no crop), 646×270 with bars left and right, and 360×270 with bars top and bottom, in that order. 1366×768 gives 480×270 with `scale_x` 2.846.
- [ ] The integer computation gives the same result on every run and platform (no float-rounding branch).

---

## Implementation Notes

- Pure `RetroGrid.compute(window_size: Vector2i)` returning width, scale, scale_x, used rect and bar sides; no node access, so it is unit-testable.
- Bars appear only outside 4:3–21:9 (rule 2); the resolution is not a player setting.

---

## Out of Scope

- Story 002: the SubViewport chain that uses these numbers
- Story 013: CRT line rows computed from `used_rect` and `scale`

---

## Files

- src/retro_rendering/retro_grid.gd
- tests/unit/retro_rendering/retro_rendering_internal_resolution_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/retro_rendering/retro_rendering_internal_resolution_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/retro-rendering/story-002-frame-chain-and-upscale.md`, `story-013-crt-over-ui.md`
