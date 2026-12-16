# Story 002: When the clock runs: contexts and time stops

> **Epic**: Day, Night & Sleep
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/day-night-sleep.md` (rule 2, States and Transitions)
**Requirement**: `TR-day-night-sleep-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: Game time stops through named stops read by `Session.game_dt`: `&"settings"` (Settings & Input, solo only), `&"transition"` (Scene Flow, solo), `&"overnight"` (placed by this module). The engine is never paused.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Game-time timers use `Session.game_dt(delta, player)`; time stops are named.
- Forbidden: Never use `SceneTree.paused` or `Engine.time_scale` to stop game time.
- Guardrail: one `game_dt` call per ticking module per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/day-night-sleep.md`, scoped to this story:*

- [ ] **AC-3 (solo):** with `game_time_paused` true (the `&"settings"` stop), 10 s leave `time_of_day` unchanged (± one frame); in the Phone context 10 s advance it 0.1667 h (± 0.01); in the Cutscene / Loading context 10 s leave it unchanged.
- [ ] The clock advances only in the Gameplay and Phone contexts: in Main Menu it does not move, read from `SettingsInput.context()`.
- [ ] This module places `Session.stop_time(&"overnight")` when the overnight starts and lifts it when the wake ends.

---

## Implementation Notes

*Derived from ADR-0002 Decision 6 and GDD rule 2:*

- The clock reads both `Session.game_dt(delta, WORLD)` and the context (Settings & Input is built at step 4, before this module, so a direct query is allowed). A transition's `&"transition"` stop already covers Cutscene / Loading in solo; the context check covers Main Menu, and in co-op the clock must not stop for one player's menu.
- Tests use a real `Session` with fixed seeds and a fake context source.
- The co-op part of AC-3 (Settings open in co-op, the clock runs) waits on Multiplayer; GDD Open Question 8 (whose Cutscene / Loading stops the host clock) is Multiplayer's.

---

## Out of Scope

- Multiplayer (Alpha): AC-3's co-op part, Open Question 8
- Story 007: the overnight itself

---

## Files

- src/day_night_sleep/day_night_sleep.gd
- tests/unit/day_night_sleep/day_night_sleep_clock_runs_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/day_night_sleep/day_night_sleep_clock_runs_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/day-night-sleep/story-001-clock-advance.md`; `production/epics/settings-input/story-006-seven-contexts.md`
- Unlocks: `production/epics/day-night-sleep/story-006-midnight-grace.md`
