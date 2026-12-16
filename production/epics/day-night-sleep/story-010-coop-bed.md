# Story 010: Co-op bed count, lie down and get up (fake players)

> **Epic**: Day, Night & Sleep
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/day-night-sleep.md` (rule 7, Formula 4)
**Requirement**: `TR-day-night-sleep-007` (partial in the epic: the host clock is covered; "all in bed" and "present players only" are not stated in an ADR; co-op transport is Alpha, ADR-0015)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0003 for the bed-handler registration)
**ADR Decision Summary**: Players are `int` slots from `Session.players()`. Player Controller registers `register_bed_handlers(lie_down, get_up)` with this module (added by ADR-0006) and publishes `player_state_changed(player, state)` with `&"in_bed"`; this module reads it to know who is in bed.
**ADR Version**: 2026-12-14 (ADR-0002); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Every per-player method carries the `int` slot; a module never stores "the player" as one value. Listeners connect in `setup()` only.
- Forbidden: Never call a module built later (Player Controller is reached only through its registered Callables and its events).
- Guardrail: ≤ 0.05 ms per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/day-night-sleep.md`, scoped to this story (fake player list until Multiplayer):*

- [ ] **AC-11 (a):** with four connected players and three in bed the overnight has not started; when the fourth gets into bed it starts that frame; with three in bed and the fourth disconnecting it starts that frame.
- [ ] **AC-11 (b):** a bed use while another player is up calls the registered `lie_down`; a waiting player's `interact` calls `get_up` and `players_in_bed` drops by 1; a waiting player moved out of In Bed by any other `place` drops `players_in_bed` by 1.
- [ ] **AC-11 (c):** a player who joins while the others are in bed counts as up, so the overnight waits for them or for midnight; two bed uses on the same frame both count.

---

## Implementation Notes

*Derived from GDD rule 7 and Formula 4:*

- `overnight_starts = (players_in_bed == players_connected) OR (time_of_day == 24 AND drift_off)`; `players_connected` is never 0.
- "In bed" follows Player Controller's published state, so any route out of In Bed counts (cross-GDD review SB).
- In solo (one player) a bed use starts the overnight at once (story 005); this story adds the waiting state.
- The "Waiting for / is in bed" HUD lines (AC-23) and the client clock (AC-18) are HUD's and Multiplayer's.

---

## Out of Scope

- Multiplayer (Alpha): real joins and leaves, AC-18
- HUD & Catch Banner epic: AC-23
- Player Controller epic: `lie_down`, `get_up`

---

## Files

- src/day_night_sleep/day_night_sleep.gd
- tests/unit/day_night_sleep/day_night_sleep_coop_bed_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/day_night_sleep/day_night_sleep_coop_bed_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/day-night-sleep/story-005-bed-starts-overnight.md`
- Unlocks: None
