# Story 008: Blackout wake and fridge reach

> **Epic**: Hunger, Munchies & Drunk
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hunger-munchies-drunk.md` (rules 12, 13; Dependencies)
**Requirement**: `TR-hunger-munchies-drunk-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (with ADR-0007 for the wake and ADR-0004 for gear data)
**ADR Decision Summary**: `wake_in_bed(player, reason)` is shared by the overnight and the blackout and is per player: only the player who blacked out is placed, at their own slot's wake point. The wake uses Scene Flow's transition contract. Nothing but the bed is reachable In Bed, so a bedded player cannot drink.
**ADR Version**: 2026-12-14 (ADR-0003); 2026-12-16 (ADR-0007)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Only the blacked-out player is placed; others carry on.
- Forbidden: A blackout never runs the overnight handover or changes the clock.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/hunger-munchies-drunk.md`, scoped to this story:*

- [ ] **AC-16:** with Chill at 60 and YAK LOCKED, the blackout places the player in the shack bed with the kayak at its dock, Gameplay input is live, the meter is 0, the state Sober and `yak_locked` false; in a co-op session only the player who blacked out is placed, at their own slot's wake point (against a fake until Day, Night & Sleep's per-player routine lands).
- [ ] **AC-17:** a co-op player In Bed has no fridge target and `drink` cannot be called; the MVP shack has no fridge object, so no beer can be drunk in play (the logic is AC-14 with a fake).
- [ ] **AC-26:** a player with non-starter gear owned and equipped who drinks the tenth beer has owned and equipped gear identical before and after.

---

## Implementation Notes

- Use the real Day, Night & Sleep wake, Player Controller and Chill where built; fakes otherwise. The blackout's play-through waits on Home & Dock Menus' fridge.
- AC-17's first clause is Interaction's rule 2 seen from here; assert it through Interaction's target query.

---

## Out of Scope

- Story 007: the blackout rules
- The fridge screen (Home & Dock Menus)

---

## Files

- tests/integration/hunger/hunger_blackout_wake_test.gd
- tests/integration/hunger/hunger_blackout_gear_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/hunger/hunger_blackout_wake_test.gd` and `hunger_blackout_gear_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hunger-munchies-drunk/story-007-beer-and-the-blackout-rules.md`, `production/epics/day-night-sleep/story-008-wake-in-bed.md`
- Unlocks: None
