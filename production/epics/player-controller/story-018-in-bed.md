# Story 018: In Bed: `lie_down` and `get_up`

> **Epic**: Player Controller
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (rule 22; Formula 2 bed limits)
**Requirement**: `TR-player-controller-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics (with ADR-0007 for the wake point)
**ADR Decision Summary**: Day, Night & Sleep (built earlier) reaches `lie_down` and `get_up` only through `register_bed_handlers(lie_down, get_up)`. `lie_down` puts a player On foot in the shack into In Bed at their slot's `lie_point`, through the 0.5 s player fade; `place(bed)` from the overnight wakes them On foot at the slot's wake point.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0007); the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Earlier modules reach Player Controller only through registrations (`register_bed_handlers`).
- Forbidden: Never call a module built later.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/player-controller.md`, scoped to this story:*

- [ ] **AC-40:** a co-op player On foot in the shack calling `lie_down(bed)` is In Bed at that slot's `lie_point` with velocity 0 and no paddle holds; `move` held for 2 s moves nothing; `look` right stops the head at `bed_yaw_max_deg` (60°); look down then up stops pitch at −20° then +40°; `get_up()` returns On foot at the slot's `bedside_point` with that marker's facing and pitch 0.
- [ ] **AC-40 (fade and placement):** `lie_down` and `get_up` play the 0.5 s fade and the camera transform does not change while the screen is not black; with the player In Bed, `place(bed)` from the overnight leaves them On foot at the slot's wake point; `lie_down` while in the Kayak changes nothing.

---

## Implementation Notes

- Use fake players on slots 1 to 4 (Day, Night & Sleep story 010 does the same); the replicated version belongs to Multiplayer.
- `move` is ignored In Bed; `look` turns the head around `lie_point`'s facing and never recentres by itself.

---

## Out of Scope

- Day, Night & Sleep: when it calls `lie_down` (its story 010)
- Multiplayer: replicating In Bed

---

## Files

- src/player_controller/player_controller.gd
- tests/integration/player_controller/player_controller_in_bed_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/player_controller/player_controller_in_bed_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-013-place-and-wake.md`, `story-017-stuck-placement-and-player-fade.md`, `production/epics/day-night-sleep/story-010-coop-bed.md`
- Unlocks: None
