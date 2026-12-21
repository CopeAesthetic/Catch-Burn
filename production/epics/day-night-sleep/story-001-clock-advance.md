# Story 001: Clock advance, day config check and frame budget

> **Epic**: Day, Night & Sleep
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/day-night-sleep.md` (rule 1, Formula 1)
**Requirement**: `TR-day-night-sleep-001`, `TR-day-night-sleep-008` (the per-frame budget, a first-story criterion per the epic)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0004 for the day-clock knobs)
**ADR Decision Summary**: There is one clock. It is a game-time module: `Main._process` calls its `tick(delta)` in build order, and it advances by `Session.game_dt(delta, Session.WORLD)`, never raw `delta`. Its knobs are declared in `knob_schema()` with ranges in code and values in `data/tuning/day_night_sleep.json`, checked at build step 3.
**ADR Version**: 2026-12-14 (ADR-0002); 2026-12-14 (ADR-0004)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW (pure logic)
**Engine Notes**: The engine caps `_process` delta after a stall (0.136 s after an 800 ms stall, verified in ADR-0007); Formula 1's own 0.1 s cap still applies.

**Control Manifest Rules (this layer)**:
- Required: Game-time timers use `Session.game_dt(delta, player)`. `Main._process(delta)` calls each game-time module's `tick(delta)`. Each system declares `knob_schema()`.
- Forbidden: Never implement `_process` in a game-time module. Never write a gameplay value in code.
- Guardrail: Game-time ticks: one `game_dt` call per ticking module per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/day-night-sleep.md`, scoped to this story:*

- [ ] **AC-1:** a new game is day 1 at `time_of_day` 6.0; after 540 s of running time at 60 fps `time_of_day` is 15.0 (± 0.01); at 1080 s it is 24.0 and never exceeds 24.0 after that.
- [ ] **AC-2:** with `day_length_s` = 720, 360 s gives 15.0 (± 0.01); with 1440, 720 s gives 15.0 (± 0.01); a frame with `dt` = 0 does not move the clock; a frame with `dt` = 0.5 advances it as if `dt` were 0.1; a config with `day_length_s` = 600 is refused, naming `day_length_s`.
- [ ] **AC-20:** a day running at 60 fps on the M1 min-spec Mac, profiled for 60 s, averages ≤ 0.05 ms per frame for this system's own processing (numbers recorded in `production/qa/evidence/`).

---

## Implementation Notes

*Derived from ADR-0002 Decisions 6–7 and GDD Formula 1:*

- `clock_rate = (24 − sunrise_hour) / day_length_s`; `time_of_day = min(24, time_of_day + clock_rate × min(dt, 0.1))`, where `dt` is `Session.game_dt(delta, WORLD)`.
- `sunrise_hour` 6.0 is a constant (art bible and brief). `day_length_s` 720–1440, default 1080, is a knob.
- Write the formula as a pure static function so the tests drive it with exact `dt` values; `tick` only feeds it.
- Doc-comment that `day_length_s` is the cadence Economy, Hunger and Chill tune against (GDD feedback loops).
- Tests free any node they build.

---

## Out of Scope

- Story 002: when the clock runs (contexts and stops)
- Story 003: phases and the other published values
- Story 012: `Main` building and ticking the module

---

## Files

- src/day_night_sleep/day_night_sleep.gd
- src/day_night_sleep/day_clock.gd
- data/tuning/day_night_sleep.json
- tests/unit/day_night_sleep/day_night_sleep_clock_test.gd
- production/qa/evidence/day-night-sleep-frame-budget.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/day_night_sleep/day_night_sleep_clock_test.gd` — must exist and pass (AC-20 is a recorded profiler check)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/session-composition/story-003-game-time-and-time-stops.md`; `production/epics/fish-database-spawn-tables/story-002-knob-schema.md`
- Unlocks: `story-002-when-the-clock-runs.md`, `story-003-phases-and-published-values.md` (in `production/epics/day-night-sleep/`)
