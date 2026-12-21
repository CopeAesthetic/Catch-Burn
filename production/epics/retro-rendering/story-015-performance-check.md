# Story 015: Performance check and the fallback order

> **Epic**: Retro Rendering
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rule 17)
**Requirement**: `TR-retro-rendering-008` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: Post + upscale + CRT must average ≤ 1.0 ms GPU and frames must hold p99 ≤ 16.67 ms. If a platform misses, the blur drops from 8 to 4 taps first, then `max_local_lights` drops 4 to 2; the 270-line height, dither, fog and shade gap never change. The Mac interim run is accepted; the Windows GPU-time run and tint cost (conditions 1b and 2) are owed before outside testers.
**ADR Version**: 2026-11-30 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: Frame-time half runs on the owner's Mac with vsync off; the GPU-time half and the Windows run are owed (P3). The min-spec PC is not yet available.

**Control Manifest Rules (this layer)**:
- Guardrail: p99 ≤ 16.67 ms; post + upscale + CRT ≤ 1.0 ms GPU per frame average.
- Required: No quality settings; the fallback is chosen per export preset, not by the player.

---

## Acceptance Criteria

*From GDD `design/gdd/retro-rendering.md`, scoped to this story:*

- [ ] **AC-31:** at 1920×1080 on the home pond at Dusk with YAK LOCKED, CRT on and Vertex wobble on, a 60 s profile on the owner's Mac (vsync off) shows frames at or under 16.67 ms at p99; the GPU half (post + upscale + CRT average ≤ 1.0 ms) is recorded as owed until the min-spec PC run, and the AC passes only on a run that meets both numbers.
- [ ] If it fails, rule 17's steps (4-tap blur, then 2 local lights once story 016 exists) are applied in order and the profile re-run, with each step's result retained.

---

## Implementation Notes

- A scripted profile scene under `tests/performance/`; the result file goes to `production/qa/evidence/`.
- When the Deck is a target, the same check runs at 1280×800 (Steam Deck-only run is not a story here).

---

## Out of Scope

- Story 016: the local-light cap (Blocked on ADR-0009)

---

## Files

- tests/performance/retro_rendering_frame_profile.gd
- production/qa/evidence/retro-rendering-015-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Check: `production/qa/evidence/retro-rendering-015-evidence.md` — profile output; the GPU half is marked owed

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/retro-rendering/story-011-yak-blur.md`, `story-013-crt-over-ui.md`
- Unlocks: None
