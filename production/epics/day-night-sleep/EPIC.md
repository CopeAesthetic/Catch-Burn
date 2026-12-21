# Epic: Day, Night & Sleep

> **Layer**: Foundation
> **GDD**: design/gdd/day-night-sleep.md
> **Architecture Module**: Day, Night & Sleep (the clock and the overnight step slots)
> **Status**: Ready
> **Stories**: 14 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Clock advance, day config check and frame budget | Logic | Ready | ADR-0002, ADR-0004 |
| 002 | When the clock runs: contexts and time stops | Logic | Ready | ADR-0002 |
| 003 | Phases, night start and published values | Logic | Ready (GDD Open Question 10 to settle at readiness) | ADR-0003 |
| 004 | Midnight warnings | Logic | Ready | ADR-0003 |
| 005 | Bed use starts the overnight (solo) | Logic | Ready | ADR-0003, ADR-0007 |
| 006 | Midnight grace | Logic | Ready | ADR-0003 |
| 007 | Overnight handover in Scene Flow's Hold | Integration | Ready | ADR-0007, ADR-0003 |
| 008 | Wake in bed and the blackout wake | Integration | Ready | ADR-0003, ADR-0007 |
| 009 | Day save section | Logic | Ready | ADR-0008 |
| 010 | Co-op bed count, lie down and get up (fake players) | Logic | Ready | ADR-0002, ADR-0003 |
| 011 | Drift-off closes menus and cancels holds | Integration | Ready | ADR-0007, ADR-0005 |
| 012 | Main wiring: step 6, tick, registrations | Integration | Ready | ADR-0002 |
| 013 | Aborted overnight | Logic | Blocked (GDD Open Question 13) | ADR-0007 |
| 014 | Quit during the overnight | Integration | Ready | ADR-0008, ADR-0012 |

GDD acceptance criteria left to other epics: AC-7 (Shade Sweet Spots, Bite Timing); AC-10, AC-13 (Inventory & Storage, Economy); AC-21 (Retro Rendering); AC-23 and AC-6's banners (HUD & Catch Banner); AC-18 and the co-op parts of AC-3 and AC-19 (Multiplayer, Alpha).

## Overview

Day, Night & Sleep is the game's clock and its bed. It runs one in-game day from sunrise to midnight in about 15 to 20 real minutes, tells every other system the time of day, and ends the day when the player goes to bed or drifts off at midnight and wakes in the bed. It owns the overnight handover: the fixed order of steps 1–5 with the wake-up save between 4 and 5, run through slots that Inventory, Deliveries & Drop Box, Economy and any `day_started` listener register handlers in, so a Foundation module never calls a Feature one. It does not own the rules behind those steps. The module is pure logic.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0002: Game Composition, Session and Game Time | One clock on `game_dt`, stopped by the pause and by solo transitions; host clock in co-op | HIGH (engine version; the APIs used are LOW) |
| ADR-0003: Event Hub and Interface Contracts | `phase_changed`, `day_started`, `warning_raised`, `woke_in_bed`; `wake_in_bed(player, reason)` | HIGH (engine version; the APIs used are LOW) |
| ADR-0007: Scene Structure and Transitions | The overnight handover through Scene Flow: context first, steps 1–4, wake-up save, step 5; the fade and the watchdog | MEDIUM |
| ADR-0008: Save Section Registry and State Ownership | The `day_number` and `time_of_day` section, clamped on load | LOW |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-day-night-sleep-001 | One clock, advancing only in Gameplay and Phone contexts and unpaused; stopped in solo transitions (rules 1–2) | ADR-0002 ✅ |
| TR-day-night-sleep-002 | Publishes `time_of_day`, `phase`, `is_night`, `seconds_to_midnight`, `day_number`; emits `phase_changed` (rule 3) | ADR-0003 ✅ |
| TR-day-night-sleep-003 | Two warnings in real seconds, once a day, none for a player in bed (rule 4, C5-01) | ADR-0003 ✅ |
| TR-day-night-sleep-004 | Midnight drift-off waits up to 20 s of game time for any catch in progress (rule 6, Formula 3) | ADR-0003 ✅ |
| TR-day-night-sleep-005 | Overnight handover: context change before input is read, steps 1–4 in fixed order, wake-up save, step 5 (rule 8) | ADR-0007 ✅ |
| TR-day-night-sleep-006 | `wake_in_bed(player, reason)` shared by the overnight and the blackout; never two at once (rule 9) | ADR-0003 ✅ |
| TR-day-night-sleep-007 | Co-op: host clock, overnight when all are in bed, per-player steps only for players in the session (rules 7–8) | ADR-0002 ⚠️ partial: the host clock is covered; "all in bed" and "present players only" are not stated (co-op is Alpha, ADR-0015) |
| TR-day-night-sleep-008 | ≤ 0.05 ms per frame (AC-20); overnight ≤ 3.3 s, black hold ≤ 1.5 s for steps 1–4 (AC-22) | ADR-0007 ⚠️ partial: the fade and watchdog are fixed, neither budget is stated; both are first-story acceptance criteria |
| TR-day-night-sleep-009 | `day_number` and `time_of_day` saved; a bad value clamped on load (rule 10) | ADR-0008 ✅ |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/day-night-sleep.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
