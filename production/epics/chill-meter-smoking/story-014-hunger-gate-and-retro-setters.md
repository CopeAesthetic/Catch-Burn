# Story 014: Hunger gate and Retro Rendering setters

> **Epic**: Chill Meter & Smoking
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (rules 12, 15)
**Requirement**: `TR-chill-meter-smoking-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline (with ADR-0003 for `can_smoke`)
**ADR Decision Summary**: The frame exposes `set_vibrance_target(v: float)` (clamped 0–2.0, eased by Formula 6) and `set_yak_blur(on: bool)`; Chill calls them for the local player only. The vibrance easing and blur state machine are pure GDScript; values are pushed to the post uniforms once per frame. Chill asks Hunger `can_smoke` by direct call.
**ADR Version**: 2026-11-30 (ADR-0001); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version
**Engine Notes**: Rendering behaviour is the ADR-0001 prototype's; no new API in this story.

**Control Manifest Rules (this layer)**:
- Required: Only the local player's meter drives the frame.
- Forbidden: Never run a world post effect at window resolution.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-27:** with Munchies maxed, `smoke` causes no hit; when Munchies fills while the meter is 60, the meter keeps draining at 0.5 points/s and is not reset.
- [ ] **AC-28:** from Sober, a Reggie hit makes Retro Rendering's `v_target` 0.15 the same frame, and its shown vibrance reaches 0.15 after 0.5 s.

---

## Implementation Notes

- AC-27 is Hunger's AC-24 from the Chill side; use the real Hunger once built (its story 012 holds the matching check), a fake `can_smoke` until then.
- Call the setters from the meter's publish step in `tick`, not from every hit, so a drain also moves vibrance.

---

## Out of Scope

- Retro Rendering's easing and blur
- Story 016: the screenshot

---

## Files

- src/chill_meter/chill_meter.gd
- tests/integration/chill_meter/chill_meter_hunger_gate_test.gd
- tests/integration/chill_meter/chill_meter_retro_setters_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/chill_meter/chill_meter_hunger_gate_test.gd` and `chill_meter_retro_setters_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/chill-meter-smoking/story-003-refusals-and-hit-gap.md`, `story-007-the-full-window-and-yak-locked.md`
- Unlocks: `story-016-yak-locked-screenshot.md`
