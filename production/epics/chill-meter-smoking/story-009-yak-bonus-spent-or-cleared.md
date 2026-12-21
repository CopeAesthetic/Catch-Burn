# Story 009: YAK LOCK bonus — spent or cleared

> **Epic**: Chill Meter & Smoking
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (rule 11, edge cases)
**Requirement**: `TR-chill-meter-smoking-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Bite Timing reports a spent flag once, by the direct call `yak_bonus_spent(player)` to Chill, only when the fish is landed; a tangle or a lost fish reports nothing. Chill publishes `yak_bonus_due(player)` as a read.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Bite Timing → Chill by call `yak_bonus_spent(player)`.
- Forbidden: none specific to this story.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-19:** with the bonus raised, a fake Bite Timing reporting a catch that spent it makes `yak_bonus_due` false; reporting the bonus not spent (a Lost Legend took the cast) leaves it true; reporting only a tangle (`line_tangled`, no catch) leaves it true.
- [ ] **AC-20:** with the bonus raised under Trout Runtz, `yak_bonus_due` becomes false with the reason `sober` when the meter reaches 0, `tier` on a Reggie hit, `left_pond` on leaving the pond and `reset` on `day_started`; a Silver Smoke hit leaves it true.

---

## Implementation Notes

- The reason is a StringName carried in a debug signal or log line the test can read; the player sees nothing.
- `left_pond` is read from the pond Chill's owner publishes (Player Controller or Fish Database area); use a fake pond signal here.

---

## Out of Scope

- Story 008: raising the flag
- Story 013: the Bite Timing end-to-end check

---

## Files

- src/chill_meter/yak_bonus.gd
- tests/unit/chill_meter/chill_meter_bonus_spend_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/chill_meter/chill_meter_bonus_spend_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/chill-meter-smoking/story-008-yak-bonus-raised-or-withheld.md`
- Unlocks: `story-013-pillar-1-integration.md`
