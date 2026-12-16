# Story 003: Walking on foot (Formula 1)

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (rules 7, 8; Formula 1)
**Requirement**: `TR-player-controller-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics
**ADR Decision Summary**: Each step Player Controller computes the wanted velocity from the GDD's formulas on its own stored velocity, sets the body's `velocity` and calls `move_and_slide()`; the body's `velocity` is never read back for the kayak. `move` is read through `held`/`axis`, never through an edge.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6)
**Engine Notes**: Physics runs at the project default 60 Hz; numbers are checked to ±2%.

**Control Manifest Rules (this layer)**:
- Required: Compute wanted velocity from the controller's own stored velocity, then `move_and_slide()`.
- Forbidden: Never read `move` in a physics step through an edge. Never write step-up code.
- Guardrail: ≤ 0.2 ms per physics step for four controllers (story 001's test must still pass).

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, scoped to this story:*

- [ ] **AC-1:** a player on foot at rest with defaults and `move` (0, 1) for 0.1 s has speed 1.58 m/s; held 0.3 s, 2.38 m/s; held 2 s, 2.50 m/s and never more.
- [ ] **AC-2:** a player walking at 2.5 m/s whose `move` becomes zero travels 0.25 m (±0.02) more and its speed is exactly 0 within 0.6 s.
- [ ] **AC-3:** `move` (1, 0), then (0, −1), then (0.707, 0.707) each settle at 2.5 m/s (sideways, backward, diagonal, relative to the body's facing); `move` (0, 0.5) settles at 1.25 m/s.

---

## Implementation Notes

- A pure function `walk_velocity(current, move, facing, dt, knobs)` makes the formula unit-testable without a body; the physics step calls it.
- No jump, sprint, crouch, climb or fall (rule 8); gravity only holds the body to the floor.

---

## Out of Scope

- Story 004: contexts and the time stop
- Story 016: the home scene's walkable edges

---

## Files

- src/player_controller/walk_movement.gd
- src/player_controller/player_controller.gd
- tests/unit/player_controller/player_controller_walk_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/player_controller/player_controller_walk_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-002-tuning-file-and-knob-schema.md`, `production/epics/settings-input/story-010-consumer-formulas.md`
- Unlocks: `story-004-contexts-and-time-stops.md`, `story-005-look-angles-and-eye-height.md`
