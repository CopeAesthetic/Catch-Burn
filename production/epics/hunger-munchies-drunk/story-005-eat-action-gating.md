# Story 005: The `eat` action's gating

> **Epic**: Hunger, Munchies & Drunk
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hunger-munchies-drunk.md` (rules 9, 11)
**Requirement**: `TR-hunger-munchies-drunk-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `eat` is a Gameplay-context action delivered by Settings & Input; Hunger asks Inventory `first_food(player)` and calls `take_food(player, food, source)` (direct calls to an earlier module). A press in a state or context that does not allow it is dropped silently.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Player Controller's state gates the press; the Cooler is the MVP's only food source.
- Forbidden: none specific to this story.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/hunger-munchies-drunk.md`, scoped to this story:*

- [ ] **AC-10:** `eat` takes one Cheese Puffs in the fixture; in Boarding, Disembarking, Capsized, In Bed, the Phone and Settings the press is dropped (nothing taken, no signal, no gap started); `eat` held for 3 s eats one food; a second press 0.3 s after an `eat` is ignored with no signal and a press at 0.6 s eats the next.
- [ ] **AC-13:** the fridge screen's `eat(player, food, fridge)` called twice within 0.1 s works both times; in the MVP shack with no fridge object, the Stash menu lists the fridge's foods and a food moved to the Cooler can be eaten with `eat`.

---

## Implementation Notes

- `eat_gap_s` (0.5) applies to the action, not to the menu path (rule 11).
- AC-13's Stash clause waits on Inventory & Storage's `first_food` and the Stash menu; run it against a fake until they exist.

---

## Out of Scope

- Story 006: what an eat does to the meters
- The fridge screen (Home & Dock Menus, Vertical Slice)

---

## Files

- src/hunger/hunger.gd
- tests/unit/hunger/hunger_eat_gating_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/hunger/hunger_eat_gating_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hunger-munchies-drunk/story-002-drain-fill-flip-and-maxed.md`
- Unlocks: `story-006-what-one-eat-does.md`
