# Story 006: What one `eat` does

> **Epic**: Hunger, Munchies & Drunk
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hunger-munchies-drunk.md` (rule 10; Formula 3)
**Requirement**: `TR-hunger-munchies-drunk-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Hunger raises `ate(player, food, munchies_before, munchies_after)`, `eat_refused(player, reason)` and `munchies_cleared(player)` on the hub; `take_food` is a command to Inventory, built earlier. A zero return from `take_food` is a refusal, never a free meal.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Food amounts come from Gear data.
- Forbidden: none specific to this story.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/hunger-munchies-drunk.md`, scoped to this story:*

- [ ] **AC-11:** Hunger phase at 40 with Cheese Puffs gives `hunger` 65 and `ate` raised; Munchies 80 with Gummy Worms gives `munchies` 35 and still Munchies; Munchies 30 with a Frozen Burrito gives Hunger phase, `munchies` 0, `hunger` 70; Maxed with a Lobster Roll gives `hunger` 100 and `munchies_cleared` raised; `hunger` 99 with a Large (70) gives 100 and the food is taken; `hunger` 100 gives `eat_refused(stuffed)` with nothing taken; an empty Cooler gives `eat_refused(no_food)`.
- [ ] **AC-12:** with `first_food` naming a food but `take_food` returning 0, `eat_refused(no_food)` is raised and no meter moves.

---

## Implementation Notes

- Formula 3 is a pure static function (phase, meters, food amounts) returning the new record and the events to raise.
- A food's `hunger` amount is not banked while Munchies stays above 0.

---

## Out of Scope

- Story 005: when `eat` is allowed
- Story 013: the Worked day

---

## Files

- src/hunger/hunger.gd
- src/hunger/eating.gd
- tests/unit/hunger/hunger_eating_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/hunger/hunger_eating_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hunger-munchies-drunk/story-002-drain-fill-flip-and-maxed.md`, `story-005-eat-action-gating.md`
- Unlocks: `story-013-the-worked-day.md`
