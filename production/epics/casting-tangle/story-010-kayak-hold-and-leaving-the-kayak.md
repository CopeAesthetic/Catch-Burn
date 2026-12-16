# Story 010: The line holds the kayak, and leaving it ends the line

> **Epic**: Casting & Tangle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/casting-tangle.md` (rules 10, 12)
**Requirement**: `TR-casting-tangle-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (with ADR-0006 for the hold)
**ADR Decision Summary**: Casting listens to `overnight_started` and cancels every non-Idle line exactly as for leaving the kayak (`charge_cancelled`, or `line_lost(player, &"left_kayak")`) before any overnight step runs, so no line survives into steps 1–4. The paddle hold named `casting` goes through Player Controller's hold API (keyed by who holds it).
**ADR Version**: 2026-12-14 (ADR-0003); 2026-12-16 (ADR-0006)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Player Controller is built at step 10 before this module; the hold is a call to an earlier module.

**Control Manifest Rules (this layer)**:
- Required: Casting cancels every non-Idle line on `overnight_started` exactly as for leaving the kayak. Earlier modules reach Player Controller only through registrations.
- Forbidden: Never leave a line, wait or catch alive into overnight steps 1–4, the wake-up save or a co-op Hold.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/casting-tangle.md`, scoped to this story:*

- [ ] **AC-21:** with a kayak at its berth, a charge starting makes Player Controller report a `casting` hold and "Get out" Refused with "Line is out"; the hold is up in each of Charging, Flying, Tangled, Waiting and Busy, thrust is ignored and `move.x` still turns the kayak; in Recovering the hold is released that step and "Get out" is Ready on the next. *Pairs with Player Controller AC-16, Interaction AC-25.*
- [ ] **AC-23:** with a line in each of Charging, Flying, Tangled, Waiting and Busy, a capsize or a `place(point)` out of Kayak makes a charge raise `charge_cancelled` and any thrown line raise `line_lost(player, left_kayak)` to a fake Bite Timing, with the line Idle that step, the hold released, and the stringer, Cooler, strains and gear unchanged item for item; a release and the state change in the same step throw nothing.
- [ ] *(rule 12, ADR-0003 D8)* `overnight_started` cancels every non-Idle line the same way with reason `left_kayak`, before any overnight step, whether by bed or at midnight.

---

## Implementation Notes

- The hold lasts from the start of Charging until the line is Recovering or Idle. Turning and `look` stay live.
- The state check each tick: when Player Controller's state is anything but Kayak and the line is not Idle, cancel at once; no Recovering delay.
- Player Controller and Interaction epics have no stories yet: use fakes for the hold and the "Get out" query.

---

## Out of Scope

- Player Controller epic: the hold itself
- Interaction epic: the "Get out" refusal text

---

## Files

- src/casting_tangle/casting_tangle.gd
- tests/integration/casting_tangle/casting_tangle_kayak_hold_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/casting_tangle/casting_tangle_kayak_hold_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/casting-tangle/story-004-flight-and-water-test.md`, `story-009-reel-in-and-busy.md`; `production/epics/day-night-sleep/story-007-overnight-handover.md`
- Unlocks: None
