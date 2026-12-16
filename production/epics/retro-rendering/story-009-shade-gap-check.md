# Story 009: Shade-gap check tool and region matching (Formula 5)

> **Epic**: Retro Rendering
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rules 6, 15, Formula 5)
**Requirement**: `TR-retro-rendering-005` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: The shade gap is ≥ 3:1 by Formula 5 in every region at every key, Brightness and CRT state; a region profile that fails is refused with the region, key and contrast named. The check runs in the build and at load.
**ADR Version**: 2026-11-30 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the pure check is LOW
**Engine Notes**: None for the pure check.

**Control Manifest Rules (this layer)**:
- Required: Region and light-key data are validated at load; content data is JSON per ADR-0004.
- Guardrail: post + upscale + CRT ≤ 1.0 ms GPU (story 015).

---

## Acceptance Criteria

*From GDD `design/gdd/retro-rendering.md`, scoped to this story:*

- [ ] **AC-11:** for every region's profile at the Sunrise, Day and Sunset keys × Brightness 0.8, 1.0, 1.2 × CRT off (`m` 1.0) and on (`m` 0.92), every case gives C ≥ 3.03; North East at Day, Brightness 1.0, CRT off gives 3.47 (± 0.01) and 3.13 at Brightness 0.8 with CRT on.
- [ ] A test profile with untinted Sunset `water_light` at `k` 0.85 is refused naming the region, the key and 2.94; `k` 0.90 is refused naming 3.01; `k` 0.92 passes.
- [ ] A test region with Lit Water luminance 0.340, and one with North East's Lit Water and Shade Water luminance 0.064 (gap 3.35), are each refused by rule 15's match, naming the region and the colour.
- [ ] The tool prints each case it evaluated and runs in the build check, so a failing profile fails the build.

---

## Implementation Notes

- Pure checker over the region data; North East is the only shipped region at MVP.
- Counted as one story: the four criteria share one function and one failure format.

---

## Out of Scope

- Story 008: the on-screen contrast measurement (AC-12)

---

## Files

- src/retro_rendering/retro_shade_gap.gd
- tools/ci/retro_shade_gap_check.gd
- tests/unit/retro_rendering/retro_rendering_shade_gap_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/retro_rendering/retro_rendering_shade_gap_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/retro-rendering/story-003-sun-and-light-keys.md`
- Unlocks: None
