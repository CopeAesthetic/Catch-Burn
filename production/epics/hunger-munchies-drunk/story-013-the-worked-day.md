# Story 013: The Worked day

> **Epic**: Hunger, Munchies & Drunk
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hunger-munchies-drunk.md` (the Worked day; Formula 2 example)
**Requirement**: `TR-hunger-munchies-drunk-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: Game-time modules advance on `Session.game_dt` with a clamped step; a test steps a fake clock at a fixed `dt`. Numbers come from the data knobs, never code.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Knob values come from data.
- Forbidden: none specific to this story.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/hunger-munchies-drunk.md`, scoped to this story:*

- [ ] **AC-28:** from the fixture with no food and a fake Chill raising `smoked(chill_gain 13)` at 0 s and every 26 s after, stepping the bar at 0.01 s, the phase flips to Munchies at 194.3 s (after the 8th hit) and `munchies_maxed` is raised at 338.0 s (the 14th hit), each within 1 s.
- [ ] **AC-29:** from the fixture with nothing smoked or eaten, the phase flips at 714.3 s, `munchies` is 80.5 at 1,080 s, 92.5 after `day_started`, and `munchies_maxed` is raised 34.3 s into the next day.

---

## Implementation Notes

- The GDD's Worked day table gives continuous averages (204 s, 343 s); the discrete results above are the checks.
- A balance regression test: if a knob default changes, this story's numbers are the first to move.

---

## Out of Scope

- Playtest questions on the starter kit's feel

---

## Files

- tests/unit/hunger/hunger_worked_day_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/hunger/hunger_worked_day_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hunger-munchies-drunk/story-004-the-cost-of-a-hit.md`, `story-006-what-one-eat-does.md`, `story-009-overnight-charge.md`
- Unlocks: None
