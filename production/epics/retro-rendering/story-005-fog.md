# Story 005: Fog function and its load check (Formula 4)

> **Epic**: Retro Rendering
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rule 4, Formula 4)
**Requirement**: `TR-retro-rendering-004` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: Fixed depth fog 32–180 m on the world viewport's environment; fog colour is the key's horizon colour. Fog values are data (render config), validated at load.
**ADR Version**: 2026-11-30 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the pure function is LOW
**Engine Notes**: None for the pure function.

**Control Manifest Rules (this layer)**:
- Required: Gameplay and render values are data-driven (render config), not hardcoded.
- Forbidden: Never replace engine depth fog with per-shader fog.
- Guardrail: post + upscale + CRT ≤ 1.0 ms GPU (story 015).

---

## Acceptance Criteria

*From GDD `design/gdd/retro-rendering.md`, scoped to this story:*

- [ ] **AC-10:** `f` is 0 at 0, 30 and 32 m, 0.5 at 106 m and 1 at 180 and 500 m at the defaults.
- [ ] The load check refuses `fog_start_m` 31 (with `cast_max_m` 29.9 and `fog_margin_m` 2) and `fog_end_m` 60 (with `fog_start_m` 32); each message names the rule broken.

---

## Implementation Notes

- Pure `fog_factor(distance_m, cfg)` and `RenderConfig.check()`; the environment reads the validated values.
- `cast_max_m` comes from Casting & Tangle's published value; tests pass it in.

---

## Out of Scope

- Story 004: the on-screen fog readout across the day

---

## Files

- src/retro_rendering/retro_fog.gd
- tests/unit/retro_rendering/retro_rendering_fog_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/retro_rendering/retro_rendering_fog_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/retro-rendering/story-004-time-of-day-look.md`
