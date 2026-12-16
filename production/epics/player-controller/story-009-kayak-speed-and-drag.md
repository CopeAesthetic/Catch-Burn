# Story 009: Kayak speed, drag and equipped kayak stats (Formula 4)

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (rule 10; Formula 4)
**Requirement**: `TR-player-controller-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics
**ADR Decision Summary**: The kayak body is floating with `y` fixed to the water height; velocity is computed on the stored 2D velocity and handed to `move_and_slide()`. Inventory calls `set_kayak(player, kayak_id)`; Player Controller resolves `paddle_speed` and `tip_resistance` through `GearDB.resolve` and uses the new values from its next step.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6)
**Engine Notes**: `move_and_slide` integrates over the engine's physics step, not `game_dt`; exact because `game_dt` is 0 or `delta`.

**Control Manifest Rules (this layer)**:
- Required: Inventory calls `set_kayak`; stats resolve through `GearDB.resolve`.
- Forbidden: Never use a `RigidBody3D` for the kayak.
- Guardrail: ≤ 0.2 ms per physics step for four controllers.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, scoped to this story:*

- [ ] **AC-12:** a Rental at rest with `move.y` 1 reaches 3.00 m/s after 1 s and 4.33 m/s after 3 s and never exceeds 4.50 m/s; `move.y` −1 settles at 2.70 m/s backward.
- [ ] **AC-13:** a Rental at 4.5 m/s with `move` zero travels 4.09 m (±0.05) and stops exactly; with a paddle hold raised instead it travels 1.02 m (±0.05) and its speed is 0.50 m/s after 0.5 s.
- [ ] **AC-14:** with the Sit-on-Top, then the Pedal, equipped, `move.y` 1 settles at 5.25 m/s, then 6.00 m/s; a kayak with no `paddle_speed` entry settles at 4.50 m/s.
- [ ] **AC-19:** with the frame cap at 30, 60 and Unlimited, the AC-12 and AC-13 runs match in distance within 1%.

---

## Implementation Notes

- Pure function `kayak_velocity(current, move, heading, holds_up, v_max, dt, knobs)`; the physics step feeds it.
- `v_max` = `paddle_max_base` + resolved `paddle_speed`; a kayak change keeps velocity and applies from the next step.
- The AC-19 test varies the render frame rate, not the physics rate; physics stays 60 Hz.

---

## Out of Scope

- Story 010: heading and holds
- Story 011: bank slide
- Gear & Item Database: the ladder values

---

## Files

- src/player_controller/kayak_movement.gd
- src/player_controller/player_controller.gd
- tests/unit/player_controller/player_controller_kayak_speed_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/player_controller/player_controller_kayak_speed_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-004-contexts-and-time-stops.md`, `production/epics/gear-item-database/story-009-loadouts-ladders-rods-and-players.md`
- Unlocks: `story-010-kayak-heading-head-yaw-and-holds.md`, `story-011-bank-slide.md`, `story-014-push-tip-and-capsize.md`
