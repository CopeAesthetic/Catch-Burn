# Story 004: Tested once at landing; the answer is held

> **Epic**: Shade Sweet Spots
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/shade-sweet-spots.md` (rules 7, 8)
**Requirement**: `TR-shade-sweet-spots-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Bite Timing asks `in_shade(point)` once when the line lands and holds the answer for the whole wait; it announces `line_shade_checked(player, in_shade)` for HUD and Audio. Shade never changes which fish bites, its weight or its rarity: it answers one yes/no fact.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Direct calls only to modules built earlier; the event carries plain values.
- Forbidden: Never make a second shade query during a wait.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/shade-sweet-spots.md`, scoped to this story:*

- [ ] **AC-7:** a line landing in shade at 20:59:50 keeps the answer Bite Timing holds (true) for that wait when night begins during it; a line landing on the frame night begins gets false.
- [ ] **AC-11:** with the bobber landing in a wedge and another landing in open water at 10:00, Bite Timing (or its stub) receives true and false once each, and no further shade query is made during either wait.

---

## Implementation Notes

- Until Bite Timing is built, a stub asks at the landing frame and holds the answer; the real module's story reuses this test.
- A cast landing on land or the bank is not tested (Casting & Tangle: a tangle).
- A spy on `in_shade` counts the queries.

---

## Out of Scope

- Bite Timing: the wait itself and the bonus

---

## Files

- tests/integration/shade/shade_landing_query_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/shade/shade_landing_query_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/shade-sweet-spots/story-003-night-clock-and-continuity.md`, `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`
- Unlocks: None (Bite Timing epic)
