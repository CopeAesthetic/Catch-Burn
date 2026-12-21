# Story 008: Speed-up and new zones after a stop

> **Epic**: Reel-in Needle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/reel-in-needle.md` (rule 6; Formula 2)
**Requirement**: `TR-reel-in-needle-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: The stop pause runs on `Session.game_dt`, so a pause or solo transition freezes it. Game-time modules are ticked by `Main` in build order and never implement `_process`.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Knob values (`stop_pause_s`, `needle_ramp`, `ramp_max_mult`) come from data.
- Forbidden: none specific to this story.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/reel-in-needle.md`, scoped to this story:*

- [ ] **AC-6:** after a stop that leaves pulls between 0 and the pulls needed, `fish` presses at 0.1, 0.2 and 0.3 s score nothing; at 0.4 s the zones have new places, the speed is 1.05× what it was and the needle moves on from the stop position in the same direction.
- [ ] **AC-28:** a Lost Legend fight (10 pulls, spare 0) with a scripted player alternating a green stop and a miss has pulls 2, 1, 2, 1… with no outcome emitted; speed after the 14th stop is 1.7 × 1.05¹⁴ = 3.3659, and after the 15th, 16th and 30th it is 3.4 (2 × `speed_0`) unchanged.

---

## Implementation Notes

- The speed-up and the new zones happen when the pause ends, not at the stop; a deciding stop (landing or escape) starts no pause.
- The cap is `ramp_max_mult × speed_0`, using the fight's starting speed (so YAK LOCKED's 1.25× raises the cap with it).

---

## Out of Scope

- Story 003: the Formula 2 values themselves (already asserted there)
- Story 009 and 010: deciding stops

---

## Files

- src/reel_in_needle/fight.gd
- tests/unit/reel_in_needle/reel_in_needle_speed_up_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/reel_in_needle/reel_in_needle_speed_up_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/reel-in-needle/story-005-stop-presses-and-pause.md`, `story-006-zone-placement-and-player-seeds.md`, `story-007-scoring-a-stop.md`
- Unlocks: None
