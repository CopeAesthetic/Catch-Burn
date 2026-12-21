# Story 010: Kayak heading, free look and paddle holds (Formulas 2, 3)

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (rules 10, 11, 13; Formulas 2, 3)
**Requirement**: `TR-player-controller-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics
**ADR Decision Summary**: Paddle holds are a set of holder names per slot (`hold_paddle`, `release_paddle`), cleared on `place`, when a capsize ends and when the state leaves Kayak. The camera's yaw in the kayak is the blended heading plus the current `head_yaw`.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6)
**Engine Notes**: `lerp_angle` for the blended heading.

**Control Manifest Rules (this layer)**:
- Required: Holds keyed by holder name; later modules call `hold_paddle`/`release_paddle` directly.
- Forbidden: Never let one system's release free another's hold.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, scoped to this story:*

- [ ] **AC-7:** a kayak with `head_yaw` 70° and look +35° has `head_yaw` 90° and an unchanged heading; `move.x` −1 for 1 s turns the heading 90° left and the camera's yaw with it, `head_yaw` still 90°.
- [ ] **AC-15:** a kayak at rest with `move.x` −1 for 2 s has turned 180° left with the position unchanged; `move` (−0.707, 0.707) turns the heading at 63.6°/s.
- [ ] **AC-16:** with Casting & Tangle and the capsize each holding the paddle, releasing Casting & Tangle's hold still ignores thrust; when the capsize ends all holds are cleared and `move.y` 1 paddles; while any hold is up, `move.x` still turns the kayak and `look` still turns the view.

---

## Implementation Notes

- `head_yaw` is 0 on boarding and never recentred automatically.
- A fake holder named `&"casting"` stands in until Casting & Tangle exists (the GDD notes its real trigger is not designed).

---

## Out of Scope

- Story 014: the capsize itself (this story raises a fake capsize hold)

---

## Files

- src/player_controller/kayak_movement.gd
- src/player_controller/player_controller.gd
- tests/unit/player_controller/player_controller_kayak_heading_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/player_controller/player_controller_kayak_heading_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-009-kayak-speed-and-drag.md`, `story-005-look-angles-and-eye-height.md`
- Unlocks: `story-008-hull-and-bow-visual.md`, `story-011-bank-slide.md`, `story-012-boarding-berth-and-disembarking.md`
