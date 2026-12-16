# Story 006: The meter's drain and when it runs

> **Epic**: Chill Meter & Smoking
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (rules 7, 8; Formula 3)
**Requirement**: `TR-chill-meter-smoking-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: `Main._process` ticks each game-time module in build order (Hunger before Chill); the module takes `Session.game_dt(delta, player)`, 0 under a stop. Phone context keeps time running; Settings in solo and Cutscene / Loading stop it.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Game-time modules are ticked by `Main` in build order.
- Forbidden: Never implement `_process` in a game-time module.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-10:** meter 78 under Trout Runtz with no further hits is Zonked until 6.0 s, Stoned until 56.0 s, High until 106.0 s, Chill until 156.0 s, and at 156.0 s the meter is 0, the state Sober, `strain_in_effect` none and `sobered` raised once; with the Full Leaf equipped and meter 100 with no window, Sober comes at 250.0 s.
- [ ] **AC-11:** in solo with meter 50, 30 s with `game_time_paused` true leaves it at 50; 30 s in the Phone context gives 35.0; a further 30 s in the Cutscene / Loading context leaves it at 35.0.

---

## Implementation Notes

- Drain is Formula 3's step: `chill_drain_base` per second (0.5), scaled by the equipped gear's `chill_drain` modifier; run it as a pure static step.
- The full-meter window and YAK LOCKED branches of the step are story 007.

---

## Out of Scope

- Story 007: the 5 s full window and YAK LOCKED
- Day, Night & Sleep's co-op Cutscene rule (its Open Question 8)

---

## Files

- src/chill_meter/chill_meter.gd
- src/chill_meter/meter_step.gd
- tests/unit/chill_meter/chill_meter_drain_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/chill_meter/chill_meter_drain_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/chill-meter-smoking/story-001-knob-checks-and-state-table.md`, `story-002-a-hit-gain-weed-and-strain.md`
- Unlocks: `story-007-the-full-window-and-yak-locked.md`
