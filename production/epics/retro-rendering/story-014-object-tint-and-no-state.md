# Story 014: Per-object tint (RetroTint) and the no-state check

> **Epic**: Retro Rendering
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rules 16, 18)
**Requirement**: `TR-retro-rendering-007` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: `RetroTint.set_tint(node, colour, w)` writes the instance uniforms `tint_colour` and `tint_w`; the land shader blends `lit + (tint − lit) × w` in linear light after per-vertex light and before fog. Water and shade ignore tint. Interactables are never drawn through a `MultiMeshInstance3D`. Retro Rendering holds no save or replicated state.
**ADR Version**: 2026-11-30 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the blend is LOW
**Engine Notes**: Tint cost on the Windows GPU is owed (ADR-0001 condition 2); tracked in story 015.

**Control Manifest Rules (this layer)**:
- Required: Tint interactables through `RetroTint.set_tint`; do not rename `tint_colour` or `tint_w`.
- Forbidden: Never draw an interactable through a `MultiMeshInstance3D`.
- Guardrail: post + upscale + CRT ≤ 1.0 ms GPU (story 015).

---

## Acceptance Criteria

*From GDD `design/gdd/retro-rendering.md`, scoped to this story:*

- [ ] **AC-33:** a lit linear channel of 0.40 tinted toward 1.0 at `w` 0.25 gives 0.55 (± 0.005); `w` 0 gives output bit-identical to the untinted colour; a tint set on the water plane or a shade shape is ignored.
- [ ] **AC-30:** a search of Retro Rendering's source files finds no save or load calls and no replicated or synchronised properties.

---

## Implementation Notes

- Pure `tint_blend(lit, tint, w)` mirrored by the shader; `RetroTint` skips nodes in group `retro_no_tint`.
- AC-30 is a CI grep script under `tools/ci/`.

---

## Out of Scope

- Interaction epic: choosing `tint_colour` and `w` each frame

---

## Files

- src/retro_rendering/retro_tint.gd
- tools/ci/retro_rendering_no_state_check.gd
- tests/unit/retro_rendering/retro_rendering_tint_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/retro_rendering/retro_rendering_tint_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/retro-rendering/story-006-land-shader-and-project-scan.md`
- Unlocks: None
