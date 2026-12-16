# Story 017: Four-meter frame budget on the Steam Deck

> **Epic**: Chill Meter & Smoking
> **Status**: Blocked — BLOCKED: the criterion is Steam Deck-only and the Deck is not a first-release target (Mac/Windows-first decision, 2026-12). Owner decision needed: profile on the min-spec Mac as Day, Night & Sleep's AC-20 does, or wait for the Deck
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (AC-31)
**Requirement**: `TR-chill-meter-smoking-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: `Main` ticks each module in build order; a module asks `Session.game_dt` once per frame. The 0.05 ms budget is neither stated nor tested by the ADR (TR-006 is partial); it is this story's criterion.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Game-time modules tick through `Main`.
- Forbidden: none specific to this story.
- Guardrail: ≤ 0.05 ms per frame for four meters.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-31:** with four players' meters running, profiled on the Steam Deck, this system's per-frame update takes under 0.05 ms in total.

---

## Implementation Notes

- A headless timing test on a dev machine can give an early number, but the criterion names the Deck; do not close on a dev-machine figure without the owner changing the AC.
- Record the profile in `production/qa/evidence/`.

---

## Out of Scope

- Any other system's budget

---

## Files

- tests/unit/chill_meter/chill_meter_frame_budget_test.gd
- production/qa/evidence/chill-meter-smoking-budget.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/chill_meter/chill_meter_frame_budget_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/chill-meter-smoking/story-011-per-player-meters-and-shared-hits.md`
- Unlocks: None
