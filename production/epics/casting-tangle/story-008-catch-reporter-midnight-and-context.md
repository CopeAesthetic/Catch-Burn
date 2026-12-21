# Story 008: Catch-in-progress reporter, midnight and context changes

> **Epic**: Casting & Tangle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/casting-tangle.md` (rules 7, 13)
**Requirement**: `TR-casting-tangle-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Bite Timing and Casting register `catch_in_progress` reporters with Day, Night & Sleep through `register_catch_reporter(reporter: Callable)`, a `(player: int) -> bool` bound method; the HUD reads the same query. A midnight drift-off waits for any catch in progress up to the grace.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: The reporter must be a bound method, never a lambda.

**Control Manifest Rules (this layer)**:
- Required: Register the `catch_in_progress` reporter in `setup`; a registration goes to an earlier module.
- Forbidden: Never leave a line alive into overnight steps 1–4.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/casting-tangle.md`, scoped to this story:*

- [ ] **AC-18:** with a Tangled line and a fake Day, Night & Sleep, this player's `catch_in_progress` is true; midnight arriving makes the drift-off wait; the line freeing makes the flag false and the overnight starts; a Waiting line at midnight reports false and the drift-off is not held.
- [ ] **AC-24:** a Flying, Waiting or Busy line carries on when the phone opens (a flight still lands 0.7 s after the throw); a Tangled line with 5 counted presses has 5 and a hold timer of 0 after the phone opens and closes; in solo with Settings open the flight does not advance.

---

## Implementation Notes

- Only a charge is cancelled by a context change; a tangle waits and loses no presses (none arrive outside Gameplay).
- Bite Timing raises its own `catch_in_progress` at the bite; Casting's flag is true only while Tangled.

---

## Out of Scope

- Day, Night & Sleep epic: the grace logic (`production/epics/day-night-sleep/story-006-midnight-grace.md`)
- Story 010: leaving the kayak

---

## Files

- src/casting_tangle/casting_tangle.gd
- tests/integration/casting_tangle/casting_tangle_midnight_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/casting_tangle/casting_tangle_midnight_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/casting-tangle/story-006-tangle-press-count.md`; `production/epics/day-night-sleep/story-006-midnight-grace.md`
- Unlocks: None
