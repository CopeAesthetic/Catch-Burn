# Story 005: The hit hold

> **Epic**: Chill Meter & Smoking
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (rule 6)
**Requirement**: `TR-chill-meter-smoking-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Chill asks Player Controller to take and release the hold `smoking` by direct call (an earlier module); holds are named and independent, so `smoking` and `casting` can be up together. A capsize releases every hold at once.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Game-time timers run through `Session.game_dt`.
- Forbidden: Never block `look` during a hold.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-8:** in the Kayak state with `move` thrust held at 4.5 m/s, a One Hitter hit holds `smoking` for 1.2 s, thrust is ignored for that time and `look` still turns the view; the Puff-Go with Trout Runtz concentrate takes no hold and thrust keeps applying; On foot takes no hold; a capsize 0.5 s into the hold releases it at once.
- [ ] **AC-9:** with a line Waiting (hold `casting` up), a One Hitter hit and 1.2 s later `smoking` is released and `casting` is still up.

---

## Implementation Notes

- Hold length is a knob (1.2 s) and an item property (the Puff-Go has none); the hold runs on game time.
- Use a fake Player Controller recording `hold(name)` and `release(name)` here; the real thrust effect is Player Controller's.

---

## Out of Scope

- Story 003: the gap timer (AC-32's 1.9 s release)
- Player Controller's thrust handling

---

## Files

- src/chill_meter/chill_meter.gd
- tests/unit/chill_meter/chill_meter_hold_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/chill_meter/chill_meter_hold_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/chill-meter-smoking/story-002-a-hit-gain-weed-and-strain.md`, `story-003-refusals-and-hit-gap.md`
- Unlocks: None
