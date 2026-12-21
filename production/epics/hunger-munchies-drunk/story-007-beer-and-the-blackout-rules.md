# Story 007: Beer and the blackout rules

> **Epic**: Hunger, Munchies & Drunk
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hunger-munchies-drunk.md` (rules 12, 13; Formula 5)
**Requirement**: `TR-hunger-munchies-drunk-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: A blackout raises `blacked_out(player)` (not the GDD's `blackout`), calls Inventory's `blackout_clear(player)` and then Day, Night & Sleep's `wake_in_bed(player, &"blackout")`, both direct calls to earlier modules. It never runs the overnight handover. While a handover has begun and `day_started` has not been raised, a `drink` is dropped.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Use `blacked_out`, not `blackout`.
- Forbidden: Never leave a catch alive into overnight steps 1–4.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/hunger-munchies-drunk.md`, scoped to this story:*

- [ ] **AC-14:** with a fake fridge holding 10 beers, 9 drunk gives `drunk` 90, 9 `drank` signals and no blackout; the tenth runs the blackout and `drunk` is 0; with `beer.drunk` 33 the fourth beer (132) is the blackout and `drunk` is 0, not 32; an empty fridge makes `drink` do nothing.
- [ ] **AC-15:** with 3 catches on the stringer, 2 Cooler stacks, strains in the dresser, food and beer in the fridge, a full Tackle Box, cash, a Drop Box and 4 log entries, and `hunger` 40, the blackout empties the stringer and the Cooler and changes nothing else; `drunk` 0; `phase`, `hunger`, `munchies`, `time_of_day` and `day_number` unchanged; no `day_started` raised and no save written; `wake_in_bed(player, blackout)` called once.
- [ ] **AC-18:** `drunk` 90 with the clock at 23:59:59.9, midnight and the tenth `drink` in the same frame: the handover begins first, the `drink` is dropped (no beer taken, `drunk` 90, no `blacked_out`, no `wake_in_bed` call) and when the fake raises `day_started` `drunk` is 0; a `drink` after the handover begins and before `day_started` is dropped; a handover falling due during a blackout's wake starts only after the wake ends.

---

## Implementation Notes

- Drunk is a counter beside the bar, not a state of it; reaching 100 runs the blackout and resets to 0.
- Ask Day, Night & Sleep whether a handover has begun (a read), never track the clock here.
- Use fakes for Inventory, the fridge and Day, Night & Sleep; story 008 runs the real wake.

---

## Out of Scope

- Story 008: the real wake and the fridge in play

---

## Files

- src/hunger/hunger.gd
- src/hunger/blackout.gd
- tests/unit/hunger/hunger_blackout_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/hunger/hunger_blackout_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hunger-munchies-drunk/story-001-config-new-record-and-bounds.md`; `production/epics/day-night-sleep/story-008-wake-in-bed.md` for the real routine
- Unlocks: `story-008-blackout-wake-and-fridge-reach.md`
