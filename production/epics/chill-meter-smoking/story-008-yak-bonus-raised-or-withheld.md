# Story 008: YAK LOCK bonus — raised or withheld

> **Epic**: Chill Meter & Smoking
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (rule 11; Formula 5)
**Requirement**: `TR-chill-meter-smoking-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Chill raises `bonus_raised(player)` and `bonus_withheld(player)` (not the GDD's `bonus_not_ready`) as hub events and publishes `yak_bonus_due(player)` as a read for Bite Timing; Bite Timing reports a spent flag back by the direct call `yak_bonus_spent(player)`.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Use `bonus_withheld`, not `bonus_not_ready`.
- Forbidden: Never let the bonus open a rarity; gear and YAK LOCKED never open one (Pillar 1).
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-17:** Trout Runtz at Lil' Puffin' Pond with the bonus armed and YAK LOCKED starting makes `yak_bonus_due` true and raises `bonus_raised` once; Silver Smoke (tier 4) does the same; Bluegill Dream or Devil Driftwood (tier 1 or 2) raises no flag and the bonus is no longer armed.
- [ ] **AC-18:** with Trout Runtz, the Dab Rig and Gas Mask, the bonus raised at t = 0 s and spent, filling and taking the extra hit at t = 150 s (meter never below 50) starts YAK LOCKED with no flag and raises `bonus_withheld` once; waiting until the meter drops below 50 (t > 160.0 s) and then filling and hitting raises the flag.

---

## Implementation Notes

- The bonus is armed at the start of the day and after the meter falls below `yak_rearm_pct` (50); only a tier-3 or tier-4 strain in its own pond raises the flag, so ask Strains' `tier_of` and `pond_of` (a fake until built).
- Formula 5 is the re-arm pace; Fish Database decides what the flag does (its `yak_lock` split, story 012 in that epic).

---

## Out of Scope

- Story 009: spending and clearing the flag
- Story 013: the end-to-end Pillar 1 check

---

## Files

- src/chill_meter/chill_meter.gd
- src/chill_meter/yak_bonus.gd
- tests/unit/chill_meter/chill_meter_bonus_raise_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/chill_meter/chill_meter_bonus_raise_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/chill-meter-smoking/story-007-the-full-window-and-yak-locked.md`
- Unlocks: `story-009-yak-bonus-spent-or-cleared.md`
