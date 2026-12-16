# Story 007: The full window and YAK LOCKED

> **Epic**: Chill Meter & Smoking
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (rules 9, 10; Formula 3)
**Requirement**: `TR-chill-meter-smoking-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0003 for the events)
**ADR Decision Summary**: The meter and YAK LOCKED timers run on `Session.game_dt`; the module raises `yak_locked(player)` and `yak_ended(player)` as hub events and publishes `yak_locked(player)` as a read for Reel-in Needle and Fish Database.
**ADR Version**: 2026-12-14 (ADR-0002); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Game-time modules are ticked by `Main`; large `dt` is handled in one step without drift.
- Forbidden: none specific to this story.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-12:** meter 90 under Trout Runtz and a hit to 100 stays 100.0 for 5.0 s and is 99.5 at 6.0 s; a hit taken 4.9 s after filling is YAK LOCKED; a hit at 5.1 s is ordinary, the meter returns to 100 and a new 5.0 s window starts.
- [ ] **AC-13:** at the start of YAK LOCKED `yak_locked` is true, `yak_blur` on, `vibrance` 1.0, `chill_state` 4, meter 100; `smoke` at 30 s raises `smoke_refused(yak_locked)` with the Cooler unchanged; at 60.0 s `yak_ended` is raised, the state is Zonked, the meter 100 with no window and 99.5 at 61.0 s.
- [ ] **AC-14:** YAK LOCKED with 1.0 s left and one step of `dt` 3.0 s has ended and the meter is 99.0; a full window with 2.0 s left and a step of 5.0 s gives meter 98.5.
- [ ] **AC-34:** a full window with 0.01 s left, one step of 0.02 s and a `smoke` press together: the window has already ended, the hit is ordinary, the meter is back at 100.0, a new 5.0 s window starts and the player is not YAK LOCKED.

---

## Implementation Notes

- Formula 3 handles a big `dt` by splitting the step at the window or YAK end, so the leftover drains once (AC-14).
- Within a step, advance timers first, then handle a press (AC-34).
- `yak_blur` and `vibrance` are published values here; pushing them to the frame is story 014.

---

## Out of Scope

- Story 008 and 009: the bonus flag
- Story 014: the frame setters

---

## Files

- src/chill_meter/chill_meter.gd
- src/chill_meter/meter_step.gd
- tests/unit/chill_meter/chill_meter_yak_lock_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/chill_meter/chill_meter_yak_lock_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/chill-meter-smoking/story-006-the-meters-drain.md`, `story-003-refusals-and-hit-gap.md`
- Unlocks: `story-008-yak-bonus-raised-or-withheld.md`, `story-014-hunger-gate-and-retro-setters.md`
