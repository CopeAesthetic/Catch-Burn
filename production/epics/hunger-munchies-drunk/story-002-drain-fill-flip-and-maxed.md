# Story 002: Drain, fill, the flip and Maxed

> **Epic**: Hunger, Munchies & Drunk
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hunger-munchies-drunk.md` (rules 3–6; Formula 2)
**Requirement**: `TR-hunger-munchies-drunk-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: `Main._process` ticks each game-time module in build order (Hunger before Chill); the module takes `Session.game_dt(delta, player)`, 0 under a stop. Settings in solo, Cutscene / Loading and the Main Menu stop game time; the Phone context does not. Events (`munchies_started`, `munchies_maxed`) go through the hub.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Hunger is built before Chill; game-time modules are ticked by `Main` in build order.
- Forbidden: Never implement `_process` in a game-time module.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/hunger-munchies-drunk.md`, scoped to this story:*

- [ ] **AC-2:** from the fixture, 100 s of game time leaves `hunger` 86.00; the Settings (solo), Cutscene / Loading or Main Menu context for 100 s moves nothing; the Phone context for 100 s, or the player In Bed in co-op, drops `hunger` by 14.00 as in Gameplay.
- [ ] **AC-3:** `hunger` 0.05 and one 1.0 s step gives phase Munchies, `munchies` 0.00 (the rest of the step discarded) and `munchies_started` raised once; `hunger` 5 and a `smoked` with `chill_gain` 13 (cost 9.1) gives the same.
- [ ] **AC-4:** Munchies phase at `munchies` 99.9 and 1 s gives `munchies` 100 and `munchies_maxed` raised once; 10 s more leaves it 100 with nothing more raised.

---

## Implementation Notes

- Formula 2 as a pure static step: drain `hunger_drain` per second in the Hunger phase, fill `munchies_fill` per second in Munchies, clamp, flip at 0, discard the remainder.
- The cost-of-a-hit crossing path reuses the flip; story 004 calls it.

---

## Out of Scope

- Story 003: gates
- Story 009: the overnight charge

---

## Files

- src/hunger/hunger.gd
- src/hunger/meter_step.gd
- tests/unit/hunger/hunger_drain_fill_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/hunger/hunger_drain_fill_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hunger-munchies-drunk/story-001-config-new-record-and-bounds.md`
- Unlocks: stories 003, 004, 006, 009, 013
