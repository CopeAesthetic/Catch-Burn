# Story 003: The `can_fish` and `can_smoke` gates

> **Epic**: Hunger, Munchies & Drunk
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hunger-munchies-drunk.md` (rules 7, 8)
**Requirement**: `TR-hunger-munchies-drunk-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `can_fish(player)` and `can_smoke(player)` are side-effect-free direct queries; Casting and Chill, built later, call Hunger, built earlier (Hunger is moved ahead of Chill in the build order). Hunger calls nothing on Chill; it hears `smoked` as an event.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Queries change nothing and raise nothing.
- Forbidden: Never call a module built later.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/hunger-munchies-drunk.md`, scoped to this story:*

- [ ] **AC-5:** when Maxed, `can_smoke` and `can_fish` are false; at `munchies` 99.99, or in the Hunger phase, both are true; in any state, calling either raises no signal and changes no value.
- [ ] **AC-9:** when Maxed, a `smoked` arriving (a hold that finished as the bar filled) leaves `munchies` 100 and raises no `munchies_maxed`.

---

## Implementation Notes

- Maxed is `munchies >= 100.0` exactly; 99.99 is not Maxed.
- Assert "no signal" with a recording fake hub; "no change" with a before/after record compare.

---

## Out of Scope

- Story 012: Casting's refusal and a line already out

---

## Files

- src/hunger/hunger.gd
- tests/unit/hunger/hunger_gates_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/hunger/hunger_gates_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hunger-munchies-drunk/story-002-drain-fill-flip-and-maxed.md`
- Unlocks: `story-012-casting-chill-and-multiplayer-integration.md`
