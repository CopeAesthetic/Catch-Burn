# Story 014: Pushes, the tip threshold and the capsize (Formula 6)

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (rules 18 to 20; Formula 6; Edge Cases)
**Requirement**: `TR-player-controller-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics
**ADR Decision Summary**: Pushes (`apply_push`, host only) are summed per player within a step and applied at the start of that player's next step, with the tip test run once on the sum. The capsize is a state and a timer on game time plus a camera dip; it moves no body. A push on a kayak not in the Kayak state is ignored.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6)
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: `apply_push` is called on the host only; the tip threshold stacks through `GearDB.resolve` for `tip_resistance`.
- Forbidden: Never tip a kayak from within this system (nothing here tips it by itself).
- Guardrail: ≤ 0.2 ms per physics step for four controllers.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, scoped to this story:*

- [ ] **AC-26:** a Rental at rest with a push of 4.5 m/s does not capsize and its speed becomes 4.0 m/s (the cap); 5.0 m/s does not capsize; 5.01 m/s capsizes. The Sit-on-Top threshold is 6.5 m/s and the Pedal's 8.0 m/s.
- [ ] **AC-27:** after a capsize begins and 3.0 s pass the player is back in Kayak at the same position and heading with speed 0, and the stringer, Cooler, strains and gear are unchanged item for item; a 20 m/s push at 3.9 s after righting does not capsize (the nudge applies, capped at 4.0 m/s) and one at 4.1 s does.
- [ ] **AC-28:** pushes of 3 m/s east and 3 m/s north in the same step give a tip test of 4.24 m/s (no capsize); two pushes of 3 m/s east give 6 m/s and capsize; pushes during a capsize, on foot, Boarding or Disembarking change nothing.

---

## Implementation Notes

- The "unchanged item for item" check uses a fake Inventory snapshot; the real Inventory is read in story 015.
- Publish a `capsized` event (ADR-0003) when a capsize begins.
- Capsize adds its own paddle hold (story 010), cleared when it ends.

---

## Out of Scope

- Story 015: the lost catch, the solo guarantee and real item checks
- Story 021: pushes from remote peers (ADR-0015)

---

## Files

- src/player_controller/push_and_tip.gd
- src/player_controller/player_controller.gd
- tests/unit/player_controller/player_controller_push_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/player_controller/player_controller_push_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-009-kayak-speed-and-drag.md`, `story-010-kayak-heading-head-yaw-and-holds.md`
- Unlocks: `story-015-capsize-costs-nothing.md`, `story-021-remote-pushes-and-coop-state.md`
