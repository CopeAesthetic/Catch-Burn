# Story 003: Phases, night start and published values

> **Epic**: Day, Night & Sleep
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/day-night-sleep.md` (rule 3, Formula 2)
**Requirement**: `TR-day-night-sleep-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Day, Night & Sleep announces `phase_changed(phase: StringName)` with phase in {`&"dawn"`, `&"day"`, `&"dusk"`, `&"night"`} through the hub's `announce_phase_changed`. It is a world event and carries no player. Other modules read the published values by query; a module pulls its initial state by query in its own `setup()`.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Emitters call `announce_<signal>(...)`; reasons and outcomes are `StringName` from the closed list beside the signal.
- Forbidden: Never write a gameplay value in code (`dawn_end_hour`, `dusk_start_hour`, `warn1_lead_s` are data).
- Guardrail: ≤ 0.05 ms per frame (story 001).

---

## Acceptance Criteria

*From GDD `design/gdd/day-night-sleep.md`, scoped to this story:*

- [ ] **AC-4:** with the defaults, `time_of_day` 7.99, 8.0, 18.99, 19.0, 20.99 and 21.0 gives phase Dawn, Day, Day, Dusk, Dusk and Night, with `is_night` true only at 21.0; `phase_changed` is announced exactly once at each of 8.0, 19.0 and 21.0; with `day_length_s` = 1440, `night_start_hour` is 21.75 and `warn2_hour` 23.25 (± 0.01).
- [ ] **AC-5:** a config with `warn2_lead_s` = 200 and `warn1_lead_s` = 180 is refused, naming `warn2_lead_s`; `dusk_start_hour` = 22 is refused, naming `dusk_start_hour`; `day_length_s` = 720 with the other defaults loads with `night_start_hour` 19.5; `day_length_s` = 720 and `warn1_lead_s` = 300 is refused, naming `dusk_start_hour`.
- [ ] `time_of_day()`, `phase()`, `is_night()`, `seconds_to_midnight()`, `day_number()` and the phase-boundary hours (`dawn_end_hour`, `dusk_start_hour`, `night_start_hour`) are queryable; `seconds_to_midnight = (24 − time_of_day) / clock_rate`.

---

## Implementation Notes

*Derived from GDD rule 3 and Formula 2:*

- Phase is derived from the clock, never stored. `night_start_hour = 24 − warn1_lead_s × clock_rate`; `warn2_hour = 24 − warn2_lead_s × clock_rate`.
- The cross-field load check (`dawn_end_hour < dusk_start_hour < night_start_hour` and `warn2_lead_s < warn1_lead_s`) refuses the config, naming the first rule broken.
- Retro Rendering and Main Menu read the phase-boundary hours by query.
- **Open — GDD Open Question 10:** whether `phase_changed` fires at the new-day step (Night → Dawn) and when a save loads mid-phase. Audio does not need it (Audio rule 11); Retro Rendering's half is open. The GDD wants it settled before the clock is implemented: decide it with the owner at `/story-readiness`, then add the AC here.

---

## Out of Scope

- Story 004: the warnings
- Retro Rendering epic: the sky and light per phase (AC-21)

---

## Files

- src/day_night_sleep/day_clock.gd
- src/day_night_sleep/day_night_sleep.gd
- tests/unit/day_night_sleep/day_night_sleep_phases_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/day_night_sleep/day_night_sleep_phases_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/day-night-sleep/story-001-clock-advance.md`; `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`
- Unlocks: `production/epics/day-night-sleep/story-004-midnight-warnings.md`
