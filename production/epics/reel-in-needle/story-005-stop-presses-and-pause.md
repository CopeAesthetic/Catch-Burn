# Story 005: Stop presses, the pause and game time

> **Epic**: Reel-in Needle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/reel-in-needle.md` (rules 3, 7; Edge Cases)
**Requirement**: `TR-reel-in-needle-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: `Main._process` calls each game-time module's `tick(delta)` in build order; the module asks `Session.game_dt(delta, player)`, which is 0 under a stop (pause, solo transition). A game-time module never implements `_process`. Per-player state lives in the module.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Game-time modules are ticked by `Main` in build order.
- Forbidden: Never implement `_process` in a game-time module.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/reel-in-needle.md`, scoped to this story:*

- [ ] **AC-3:** a needle at 0.30 moving right is still at 0.30 moving right after `game_time_paused` is true for 10 s; a stop pause with 0.2 s left still has 0.2 s left after the same pause.
- [ ] **AC-7:** a fight with no press for 600 s of game time is still Fighting with pulls unchanged, and no `fish_landed`, `fish_escaped` or `catch_resolved` is emitted.
- [ ] **AC-22:** a press in the step the stop pause ends scores a stop; two presses in one step score one; `catch_cancelled` and a press in the same step score no stop and emit nothing; `yak_locked` turning true in the same step as `fish_hooked` leaves the fight not under YAK LOCKED.

---

## Implementation Notes

- `tick(delta)` takes `dt = Session.game_dt(delta, player)`; a fake clock steps at 1/60 s in tests.
- Within a step, handle in this order: `catch_cancelled`, pause countdown, then at most one press. This makes AC-22's four cases fall out of one ordering.
- There is no fight timeout; Day, Night & Sleep's midnight grace ends a fight (story 012).

---

## Out of Scope

- Story 007: what a press scores
- Story 008: what the pause ends with (speed-up and zones)

---

## Files

- src/reel_in_needle/reel_in_needle.gd
- src/reel_in_needle/fight.gd
- tests/unit/reel_in_needle/reel_in_needle_press_timing_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/reel_in_needle/reel_in_needle_press_timing_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/reel-in-needle/story-002-fight-start-and-fixed-setup.md`
- Unlocks: `story-007-scoring-a-stop.md`, `story-008-speed-up-and-re-zone.md`, `story-010-escape-and-cancel.md`
