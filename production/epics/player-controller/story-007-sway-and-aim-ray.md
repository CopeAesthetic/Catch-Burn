# Story 007: Kayak sway and the aim ray

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (rules 6, 12; Formula 7)
**Requirement**: `TR-player-controller-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics
**ADR Decision Summary**: `aim_ray` is two queries, `aim_origin(player)` and `aim_direction(player)`, with no sway, bob or roll. For the local player they give the pose last presented; for any other slot, the current physics pose. Sway is purely visual, scaled by one `sway_scale`.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6)
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: `aim_origin`/`aim_direction` never include sway, bob or roll.
- Forbidden: Never let any system but Retro Rendering read the swayed camera.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, scoped to this story:*

- [ ] **AC-10:** a kayak at 4.5 m/s with sway on, with `aim_ray` sampled over 4 s, keeps its origin height at 1.15 m (±0.001) and roll 0 every frame, while the rendered camera's roll varies.
- [ ] **AC-30:** a Rental at a steady 4.5 m/s over 4 s of captured frames peaks at 3.1° roll (±0.1) every 2.0 s with a 3 cm bob; the Pedal at 6.0 m/s peaks at 3.5°; `sway_scale` 0 gives roll and bob 0; on foot, roll and bob are always 0.

---

## Implementation Notes

- Formula 7 is a pure function of speed, time and `sway_scale`; the camera adds it after the blended pose (story 006).
- Evidence: retained captures and sign-off in `production/qa/evidence/player-controller-sway-evidence.md`; the AC-10 half is an automated unit test.

---

## Out of Scope

- Interaction's use of `aim_ray` (Interaction epic)
- Story 008: hull visual

---

## Files

- src/player_controller/sway.gd
- src/player_controller/player_controller.gd
- tests/unit/player_controller/player_controller_aim_ray_test.gd
- production/qa/evidence/player-controller-sway-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: retained captures + lead sign-off in `production/qa/evidence/player-controller-sway-evidence.md`; Logic half: `tests/unit/player_controller/player_controller_aim_ray_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-006-camera-interpolation-and-fov.md`, `story-009-kayak-speed-and-drag.md`
- Unlocks: Interaction and Casting & Tangle epics (they read `aim_ray`)
