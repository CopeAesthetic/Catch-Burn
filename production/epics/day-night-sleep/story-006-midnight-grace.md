# Story 006: Midnight grace

> **Epic**: Day, Night & Sleep
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/day-night-sleep.md` (rule 6, Formula 3)
**Requirement**: `TR-day-night-sleep-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Bite Timing and Casting register `catch_in_progress` reporters with Day, Night & Sleep (`register_catch_reporter(reporter: Callable)`, `(player: int) -> bool`), because they are built later. `overnight_started(&"midnight")` is emitted only when no catch is in progress or the grace has run out; on it, Casting and Bite Timing end every line (ADR-0003 Decision 8).
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Registered Callables must be bound methods (a freed module's bound method reports `is_valid()` false).

**Control Manifest Rules (this layer)**:
- Required: An earlier module that must ask a later one uses a registration (a `Callable` handed over at build time). Game-time timers use `Session.game_dt`.
- Forbidden: Never call a module built later.
- Guardrail: ≤ 0.05 ms per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/day-night-sleep.md`, scoped to this story:*

- [ ] **AC-9 (a):** with no catch in progress, the overnight starts as the clock reaches 24.0; with a fake reporter that clears 8 s after midnight it starts 8.0 s later with the clock held at 24.0; with one that never clears it starts 20.0 s later.
- [ ] **AC-9 (b):** with the flag raised 0.5 s before midnight (FISH ON, hook not set), the clock holds at 24.0 and the overnight starts when the flag clears, or 20.0 s after midnight if it never does; with two players, one clearing at 8 s and one with none, it starts 8.0 s later.
- [ ] **AC-9 (c):** in solo with a flag that never clears and Settings opened 5 s into the grace for 10 s, the overnight starts 20.0 s of game time after midnight (30 s of real time) and the catch is not cut off earlier.

---

## Implementation Notes

*Derived from GDD rule 6 and Formula 3:*

- `drift_off = (no player has catch_in_progress) OR (midnight_hold_s >= midnight_grace_s)`; `midnight_hold_s` counts game time (`game_dt`), so it stops in the solo pause. `midnight_grace_s` 5–45, default 20, is a knob.
- This module reads only the flags (OR across reporters, per player) and never asks how long a catch has left. No bite starts after 24:00 (Bite Timing rule 14), so the hold cannot be stretched.
- AC-9's "the catch is cancelled" at 20 s is done by Casting and Bite Timing on `overnight_started` (Event Hub story 008); here assert only that the overnight started.
- Players are iterated as `Session.players()`.

---

## Out of Scope

- Event Hub story 008: lines ended on `overnight_started`
- HUD epic: "Midnight. Land it and you're out." (HUD rule 15)

---

## Files

- src/day_night_sleep/day_night_sleep.gd
- tests/unit/day_night_sleep/day_night_sleep_midnight_grace_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/day_night_sleep/day_night_sleep_midnight_grace_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/day-night-sleep/story-002-when-the-clock-runs.md`
- Unlocks: `production/epics/day-night-sleep/story-007-overnight-handover.md`
