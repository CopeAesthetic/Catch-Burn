# Story 010: Vibrance function and ramp (Formula 6)

> **Epic**: Retro Rendering
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rule 7, Formula 6)
**Requirement**: `TR-retro-rendering-006` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: Vibrance runs in `PostViewport` on the colour after Brightness, at internal resolution, in linear light; it changes saturation only and keeps luminance. `v_shown` eases toward the local player's published `vibrance`.
**ADR Version**: 2026-11-30 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the pure functions are LOW
**Engine Notes**: A GDScript mirror of the shader function makes AC-15 unit-testable.

**Control Manifest Rules (this layer)**:
- Forbidden: Never put a world post effect at window resolution.
- Required: Per-player visuals read only the local player's values (Pillar 5).
- Guardrail: post + upscale + CRT ≤ 1.0 ms GPU (story 015).

---

## Acceptance Criteria

*From GDD `design/gdd/retro-rendering.md`, scoped to this story:*

- [ ] **AC-15:** a grey pixel is unchanged at `v` 0, 0.15, 1.0 and 2.0; Spruce `#3E5A45` at `v` 1.0 gives `#176032` (± 1 per channel); for 10,000 seeded colours at `v` 0.15, 0.6, 1.0 and 2.0 every channel lies in 0–1 and Y matches the input within 1e-6; `v` −0.5 and 3.0 clamp to 0 and 2.0.
- [ ] **AC-16:** with `vibrance_ramp` 0.3, `v_shown` reaches 0.15 at 0.5 s (± one frame) from a target step 0 → 0.15; a target change to 0.6 at `v_shown` 0.10 continues from 0.10 without resetting.
- [ ] **AC-18:** the same frozen view at Sober and at `vibrance` 1.0 with the blur off (debug switch), at Brightness 1.0 and 1.2, converted to greyscale differs by no more than 3/31 per pixel and 1/31 in frame mean. Screenshots retained.

---

## Implementation Notes

- `vibrance` comes from Chill Meter & Smoking; use a settable fake until that epic lands.
- Co-op peers' vibrance is story-free here (AC-19 is out of scope, Alpha).

---

## Out of Scope

- Story 011: the blur
- Story 012: Brightness and dither

---

## Files

- src/retro_rendering/retro_vibrance.gd
- src/retro_rendering/shaders/retro_post.gdshader
- tests/unit/retro_rendering/retro_rendering_vibrance_test.gd
- production/qa/evidence/retro-rendering-010-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/retro_rendering/retro_rendering_vibrance_test.gd` — must exist and pass
- Visual: AC-18 screenshots in `production/qa/evidence/retro-rendering-010-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/retro-rendering/story-002-frame-chain-and-upscale.md`
- Unlocks: `story-011`, `story-012`
