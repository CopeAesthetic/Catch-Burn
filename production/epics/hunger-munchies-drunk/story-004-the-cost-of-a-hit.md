# Story 004: The cost of a hit

> **Epic**: Hunger, Munchies & Drunk
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hunger-munchies-drunk.md` (rule 8; Formula 1)
**Requirement**: `TR-hunger-munchies-drunk-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Hunger subscribes to the hub's `smoked(player, strain, chill_gain, mg_taken)` and applies the cost in that step; it is a listener, not a caller of Chill. A bad payload is refused with an error naming the value.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Hunger hears `smoked` as an event.
- Forbidden: Never call Chill from Hunger.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/hunger-munchies-drunk.md`, scoped to this story:*

- [ ] **AC-7:** `smoked` with `chill_gain` 13 in the Hunger phase gives `hunger` 90.90; Munchies phase at `munchies` 40 gives 53.00; `chill_gain` 210 takes 50.00 in both phases; 0.5 takes 0.35 (Hunger) and 0.50 (Munchies); 71.43 in Hunger and 50 in Munchies cost exactly 50.00 (the cap's edge) and 480 costs 50.00.
- [ ] **AC-8:** two hits with the same `chill_gain` and `mg_taken` of 80 and 600 cost the same; `chill_gain` 0, −1 or not a number is refused with an error naming the value and no meter moves.

---

## Implementation Notes

- Formula 1 is `min(hit_cost_cap, rate × chill_gain)` with the rate by phase; a pure static function.
- A hit that crosses 0 in the Hunger phase uses the flip from story 002 (remainder discarded).

---

## Out of Scope

- Story 003: the Maxed case of `smoked` (AC-9)

---

## Files

- src/hunger/hunger.gd
- src/hunger/hit_cost.gd
- tests/unit/hunger/hunger_hit_cost_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/hunger/hunger_hit_cost_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hunger-munchies-drunk/story-002-drain-fill-flip-and-maxed.md`
- Unlocks: `story-013-the-worked-day.md`
