# Story 012: Boarding, the berth and disembarking (Formula 8)

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (rules 15, 16; Formula 8; States and Transitions)
**Requirement**: `TR-player-controller-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions (with ADR-0006)
**ADR Decision Summary**: Player Controller is built after Scene Flow, so it calls `scene.transition()` directly for the push-off and the climb-out, and reads the area's facts (water height, berths, `launch_point`, `disembark_point`) from `scene.current_area()` on `area_ready`. It puts the player in the Kayak or On foot state during the transition's Hold and releases it. At MVP the push-off is Scene Flow's fade-only transition; `move`, `look` and `interact` read zero through the Cutscene / Loading context. A berthed kayak is recognised by `kayak_slot(collider_id)`.
**ADR Version**: 2026-12-16 (ADR-0007, ADR-0006)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0007)
**Engine Notes**: None beyond ADR-0006's.

**Control Manifest Rules (this layer)**:
- Required: Call Scene Flow directly (built earlier); read area facts on `area_ready`; announce `player_state_changed` on each state change.
- Forbidden: Never reference the `Players` subtree from an area node.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, scoped to this story:*

- [ ] **AC-20:** a player on foot facing the kayak at the dock who presses `interact` goes Boarding then Kayak; the kayak is at `launch_point` facing the launch heading with `head_yaw` 0, speed 0 and `at_berth` false.
- [ ] **AC-21:** a Rental coasting from 4.5 m/s with the paddle released 5.7 m from its berth turns `at_berth` true at 3.0 m out; drifting to 3.5 m at 1.0 m/s keeps it true; at 3.8 m it is false; a kayak at 2.0 m out moving at 2.0 m/s reads false.
- [ ] **AC-22:** with `at_berth` true, `interact` goes Disembarking then On foot at `disembark_point` with the kayak at its berth.

---

## Implementation Notes

- If Scene Flow aborts the push-off or climb-out (watchdog), Boarding returns to On foot on the dock and Disembarking to Kayak at the berth, so input is never left dropped (GDD Edge Cases).
- If `interact` on the kayak and a `place` happen in the same frame, `place` wins and the `interact` is dropped.
- Interaction's "Get in" and "get out" prompts are Interaction's; use a fake request call until that epic is built.

---

## Out of Scope

- Interaction epic: prompt and the kayak target
- Story 013: `place`

---

## Files

- src/player_controller/player_controller.gd
- src/player_controller/berth.gd
- tests/integration/player_controller/player_controller_boarding_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/player_controller/player_controller_boarding_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-010-kayak-heading-head-yaw-and-holds.md`, `production/epics/scene-flow-loading/story-010-overnight-through-scene-flow.md`, `production/epics/scene-flow-loading/story-007-area-contract.md`
- Unlocks: `story-013-place-and-wake.md`
