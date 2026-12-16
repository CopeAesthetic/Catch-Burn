# Story 004: Time-of-day look, overnight continuity and pinned menu time

> **Epic**: Retro Rendering
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rules 4, 14)
**Requirement**: `TR-retro-rendering-004` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: Sky, light direction, tint and fog colour follow `time_of_day`; fog is engine depth fog at fixed 32–180 m with the horizon colour; a scene may pin its own time (the main menu pins Sunset).
**ADR Version**: 2026-11-30 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: Engine depth fog stays; per-shader fog only if ADR-0001 acceptance condition 4 fails (off-axis fog at casting range is verified here).

**Control Manifest Rules (this layer)**:
- Forbidden: Never replace engine depth fog with per-shader fog unless ADR-0001's condition 4 fails.
- Required: Environment uses the linear tonemapper at exposure 1.0.
- Guardrail: post + upscale + CRT ≤ 1.0 ms GPU (story 015).

---

## Acceptance Criteria

*From GDD `design/gdd/retro-rendering.md`, scoped to this story:*

- [ ] **AC-8:** on the home pond at `time_of_day` 6.0, 12.0, 19.5, 21.0 and 23.9 the sky, light direction and tint differ in each, and the debug fog readout for a surface at 100 m shows `f` = 0.459 in all five. Screenshots retained.
- [ ] **AC-9:** with the overnight at the defaults (Day, Night & Sleep AC-22), no frame showing any world pixel shows the jump from the Night key to the Sunrise key, captured from the start of the fade out to the end of the fade up.
- [ ] **AC-28:** the main menu captured twice 60 s apart shows identical light (pinned Sunset/Dusk). Screenshots retained.

---

## Implementation Notes

- Fog readout is a debug label reading story 005's `fog_factor`; AC-8 needs story 005's function.
- AC-9 needs Scene Flow's overnight cover (Day, Night & Sleep stories 007–008); use the fake transition until it lands.
- The pinned time is chosen by Main Menu & Intro (`night_start_hour`); expose `RetroFrame.pin_time(hour)` and `unpin_time()`.

---

## Out of Scope

- Story 003: the sampling maths
- Story 005: the fog formula

---

## Files

- src/retro_rendering/retro_frame.gd
- production/qa/evidence/retro-rendering-004-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: `production/qa/evidence/retro-rendering-004-evidence.md` — retained screenshots and the AC-9 frame capture, plus lead sign-off

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/retro-rendering/story-002-frame-chain-and-upscale.md`, `story-003-sun-and-light-keys.md`, `story-005-fog.md`
- Unlocks: None
