# Story 009: Landing the fish

> **Epic**: Reel-in Needle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/reel-in-needle.md` (rules 8, 10; Edge Cases)
**Requirement**: `TR-reel-in-needle-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `fish_landed(player, catch_result)` is announced on the hub (Inventory and the Fishing Log listen, in subscriber order) before the direct call `catch_resolved(player, landed)` ends the catch on Bite Timing. `catch_cancelled` closes a catch silently. The Log's `caught` rises in the `fish_landed` step.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Announce `fish_landed`, then call `catch_resolved`, in the same step.
- Forbidden: Never emit `catch_finished` from here; Bite Timing owns it.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/reel-in-needle.md`, scoped to this story:*

- [ ] **AC-8:** a Common at pulls 2 of 3 with the real Fishing Log and a fake Inventory and Bite Timing, on a green stop: in that same step `fish_landed(p, catch_result)` reaches both, then `catch_resolved(p, landed)` reaches Bite Timing, in that order; the state is Idle and the Log's `caught` for that entry has risen by 1.
- [ ] **AC-29:** a stop that lands the fish followed one step later by `catch_cancelled(p)` had already emitted `needle_stopped`, `fish_landed` and `catch_resolved(landed)`, and the cancel finds no fight and emits nothing; the same deciding stop and `catch_cancelled(p)` in the same step handle the cancel first, score no stop and emit nothing.

---

## Implementation Notes

- A deciding stop emits `needle_stopped` first, then `fish_landed`, then calls `catch_resolved`; none is deferred to a later step.
- The Log and Inventory listeners are real or fake according to what is built; the order assertion is on the hub's subscriber order (see `production/epics/event-hub/story-007-fish-landed-listener-order.md`).

---

## Out of Scope

- Story 010: escape and cancel
- Inventory's stringer and the Log's entry logic

---

## Files

- src/reel_in_needle/fight.gd
- src/reel_in_needle/reel_in_needle.gd
- tests/integration/reel_in_needle/reel_in_needle_landing_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/reel_in_needle/reel_in_needle_landing_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/reel-in-needle/story-007-scoring-a-stop.md`, `production/epics/event-hub/story-007-fish-landed-listener-order.md`
- Unlocks: `story-011-gear-and-bite-timing-integration.md`
