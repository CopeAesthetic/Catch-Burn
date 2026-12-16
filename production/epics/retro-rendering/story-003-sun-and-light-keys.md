# Story 003: Sun direction and light keys over the day (Formulas 2, 3)

> **Epic**: Retro Rendering
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rule 4, Formulas 2, 3, edge cases)
**Requirement**: `TR-retro-rendering-004` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: Light, tint and fog colour follow the clock; the sun direction is a pure function of `time_of_day`, the night-start hour and `pond_north_deg`. Light keys (Sunrise, Day, Sunset, Night) are blended by phase hours from Day, Night & Sleep. One `DirectionalLight3D` with shadows off; linear tonemapper at exposure 1.0.
**ADR Version**: 2026-11-30 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the pure functions are LOW
**Engine Notes**: None for the pure functions.

**Control Manifest Rules (this layer)**:
- Required: Pure functions take their inputs as parameters; tests build with fixed values.
- Forbidden: No light casts shadows; no `DirectionalLight3D` shadow or specular.
- Guardrail: post + upscale + CRT ≤ 1.0 ms GPU (story 015).

---

## Acceptance Criteria

*From GDD `design/gdd/retro-rendering.md`, scoped to this story:*

- [ ] **AC-6:** `sun_direction` at the defaults gives t 6.0 → 90° / 10°, t 9.0 → 126° / 38.2° (± 0.1°), t 13.5 → 180° / 58°, t 21.0 → 270° / 10°; `night_start_hour` 16.5 at t 13.5 gives 218.6° / 47.5°; `pond_north_deg` 90 adds 90° to every azimuth; elevation is never below 10° from 6.0 to `night_start_hour`; two runs are bit-identical.
- [ ] **AC-7:** light sampling at t 7.0 is the Sunrise/Day midpoint, 13.0 is Day, 20.0 is the Day/Sunset midpoint, 21.0 is Sunset, 21.5 gives `w_night` 0.5, 23.0 is Night; sampling 6.0 to 24.0 in 0.001 h steps changes no channel by more than 0.01 between neighbours.
- [ ] **AC-29:** `time_of_day` 25.0 gives the light at 24.0 and logs one warning; a region with no light profile uses North East's profile and the error names the region.

---

## Implementation Notes

- Pure functions in a `retro_light.gd` helper (no node access); `RetroFrame` applies the sampled values to the environment and sun each frame.
- Phase boundaries come from Day, Night & Sleep's published values; tests pass them in.

---

## Out of Scope

- Story 004: the on-screen look, fog readout, overnight continuity, pinned menu time
- Story 009: shade-gap check on the keys

---

## Files

- src/retro_rendering/retro_light.gd
- tests/unit/retro_rendering/retro_rendering_sun_and_light_keys_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/retro_rendering/retro_rendering_sun_and_light_keys_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None (a fake supplies `time_of_day` and phase hours)
- Unlocks: `production/epics/retro-rendering/story-004-time-of-day-look.md`
