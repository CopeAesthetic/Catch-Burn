# Story 002: A hit — gain, weed taken and strain in effect

> **Epic**: Chill Meter & Smoking
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (rules 1, 3, 5; Formulas 1 and 2)
**Requirement**: `TR-chill-meter-smoking-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: A hit takes weed by a direct call to Inventory (`take_mg`, a command to an earlier module) and announces `smoked(player, strain, chill_gain, mg_taken)` on the hub; Hunger hears it as an event. Chill publishes the Chill state and the strain in effect as reads.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Hunger is built before Chill; Chill asks Hunger `can_smoke`, and Hunger hears `smoked` as an event.
- Forbidden: Never use a GDD name the ADR-0003 list renames.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-1:** with the fixture (Sober, Kayak state, One Hitter, 7,000 mg Reggie flower in the Cooler), one `smoke` press leaves the Cooler at 6,900 mg, the meter 13.0, the state Chill, `strain_in_effect` Bluegill Dream, exactly one `smoked(player, Bluegill Dream, 13.0, 100)` raised and the hold `smoking` up; holding `smoke` for 3 s is still one hit.
- [ ] **AC-3:** a Cooler whose only Reggie stack holds 40 mg gives meter +13.0, `smoked` with `mg_taken` 40 and the stack gone; the next press with no other usable kind raises `smoke_refused(no_weed)` and changes nothing.
- [ ] **AC-4:** at meter 40 under Reggie with Trout Runtz (Top Shelf) flower chosen, a hit gives meter 66.0 and `strain_in_effect` Trout Runtz (the last smoked takes over; the meter carries on).
- [ ] **AC-7:** Trout Runtz from Sober gives meter and `mg_taken`: One Hitter 26.0 and 100; Beaker Bong 52.0 and 200; Blunt Wrap with Gas Mask 78.0 and 600; Trout Runtz concentrate gives Nectar Collector 52.0 and 80, and Dab Rig with Gas Mask 100 (from `chill_gain` 156.0, reported unclamped) and 160.

---

## Implementation Notes

- Formula 1 (chill gained) and Formula 2 (weed taken) are pure static functions; the hit calls them, then `take_mg`, then emits.
- `chill_gain` is reported unclamped in `smoked`; the meter is clamped to 100.
- The hit's hold is story 005; refusals are story 003. Use a fake Inventory and a fake Hunger (`can_smoke` true) here.

---

## Out of Scope

- Story 003: refusals and the hit gap
- Story 004: choosing the kind
- Story 005: the hold

---

## Files

- src/chill_meter/chill_meter.gd
- src/chill_meter/hit_formulas.gd
- tests/unit/chill_meter/chill_meter_hit_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/chill_meter/chill_meter_hit_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/chill-meter-smoking/story-001-knob-checks-and-state-table.md`
- Unlocks: stories 003–011
