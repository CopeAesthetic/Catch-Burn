# Story 010: Escape and cancel

> **Epic**: Reel-in Needle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/reel-in-needle.md` (rules 9, 10)
**Requirement**: `TR-reel-in-needle-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: A lost fish emits `fish_escaped(player)` and then calls `catch_resolved(player, lost)`; `fish_landed` is never emitted. `catch_cancelled(player)` from Bite Timing closes a fight silently, in Fighting or in the stop pause, with no event and no call back.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: `catch_cancelled` closes the catch silently.
- Forbidden: Never emit `catch_finished` for a catch that ends silently.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/reel-in-needle.md`, scoped to this story:*

- [ ] **AC-9:** at pulls 0 and spare 0, a missing stop emits `fish_escaped(p)` then `catch_resolved(p, lost)` in that same step; the state is Idle and no `fish_landed` is emitted.
- [ ] **AC-10:** `catch_cancelled(p)` in Fighting, and separately in the stop pause, leaves the state Idle and emits no `fish_landed`, `fish_escaped`, `needle_stopped` or `catch_resolved`.

---

## Implementation Notes

- A lost fish costs the cast and nothing else; no state outlives the fight.
- Assert on a fake hub's recorded emissions and a fake Bite Timing's recorded calls, in order.

---

## Out of Scope

- Story 009: the landing path
- Story 012: the cancel that midnight grace causes

---

## Files

- src/reel_in_needle/fight.gd
- tests/unit/reel_in_needle/reel_in_needle_escape_cancel_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/reel_in_needle/reel_in_needle_escape_cancel_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/reel-in-needle/story-007-scoring-a-stop.md`
- Unlocks: `story-012-input-and-midnight-integration.md`
