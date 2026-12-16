# Story 007: Vertex snap and wobble (Formula 7)

> **Epic**: Retro Rendering
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rule 8, Formula 7)
**Requirement**: `TR-retro-rendering-003` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: Snap and affine UVs live in `retro_land.gdshader`; the water plane and shade shapes never snap; the UI never wobbles. Vertex wobble is a setting (default On) read through Settings & Input.
**ADR Version**: 2026-11-30 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: The snap maths exists as a pure GDScript mirror so the AC-20 values are unit-testable; the shader implements the same function.

**Control Manifest Rules (this layer)**:
- Required: The HUD and Audio read `value(setting)` once in `setup()` and again on `setting_changed` (applies to Vertex wobble).
- Forbidden: Never snap the water plane or a shade shape.
- Guardrail: post + upscale + CRT ≤ 1.0 ms GPU (story 015).

---

## Acceptance Criteria

*From GDD `design/gdd/retro-rendering.md`, scoped to this story:*

- [ ] **AC-20:** at `snap_step_px` 1.5 on a 480-wide frame, pixel 316.10 gives 316.5 and 317.30 gives 318.0; at step 1.0 every position rounds to a whole pixel; the load check refuses 0.9; a vertex with clip w ≤ 0, a vertex of an exempt mesh (water plane, shade shape) and any vertex with Vertex wobble off are returned unchanged.
- [ ] **AC-21:** panning at 10°/s past a prop, 10 consecutive frames with wobble On show the prop's silhouette vertices moving in steps of at least 1 internal pixel and the water edge and HUD never stepping; with Off no step-jumps appear. Captures retained; lead sign-off.

---

## Implementation Notes

- Pure `snap_position(px, step, w_clip, exempt, enabled)` in `retro_snap.gd`, mirrored by the shader function.
- Settings & Input supplies the toggle; a fake setting source in tests.

---

## Out of Scope

- Story 006: lighting and texture sampling in the same shader
- Story 008: the water shader

---

## Files

- src/retro_rendering/retro_snap.gd
- src/retro_rendering/shaders/retro_land.gdshader
- tests/unit/retro_rendering/retro_rendering_vertex_snap_test.gd
- production/qa/evidence/retro-rendering-007-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: `production/qa/evidence/retro-rendering-007-evidence.md` — retained capture sequences plus lead sign-off
- Logic: `tests/unit/retro_rendering/retro_rendering_vertex_snap_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/retro-rendering/story-006-land-shader-and-project-scan.md`
- Unlocks: None
