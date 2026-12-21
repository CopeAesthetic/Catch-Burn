# Story 008: Midnight drift-off ends every line before overnight step 1

> **Epic**: Event Hub
> **Status**: Blocked — BLOCKED: needs Day, Night & Sleep (the `overnight_started` emitter and overnight steps), Casting & Tangle and Bite Timing, which are not written or built yet. ADR-0003 is Accepted; unblock when those modules exist.
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0003 is the design record)
**Requirement**: `TR-event-hub-???` — no TR exists: this module has no GDD. Traces to ADR-0003 Decision 8 (closes S-10) and its Validation Criteria; the behaviour serves TR-casting-tangle-003 and TR-day-night-sleep-006.
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Casting & Tangle listens to `overnight_started` and cancels every non-Idle line as it does for leaving the kayak (a charge raises `charge_cancelled`; a thrown line raises `line_lost(player, &"left_kayak")`). Bite Timing ends a wait silently and a Biting or Hooked catch as `catch_finished(player, &"line_lost")`, emitting `catch_cancelled` only when the catch was Hooked. No line, wait or catch survives into overnight steps 1–4. At midnight, `overnight_started(&"midnight")` is emitted only once no catch is in progress or the grace has run out.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Relies on synchronous, depth-first dispatch (story 001 items 1 and 3): the cancellations finish inside the `overnight_started` dispatch, before Day, Night & Sleep starts the transition.

**Control Manifest Rules (this layer)**:
- Required: Day, Night & Sleep emits `overnight_started` before the transition's Cover. Every per-player signal takes `player: int` first.
- Forbidden: Never rely on another listener of the same signal having run.
- Guardrail: Event dispatch is synchronous.

---

## Acceptance Criteria

*From ADR-0003 Decision 8 and its Validation Criteria, scoped to this story:*

- [ ] `overnight_started(&"midnight")` with three fake players whose lines are Waiting, Biting and Fighting (Hooked) leaves every line Idle and `catch_in_progress` false for every player, before overnight step 1 runs.
- [ ] The Biting and Fighting players each get `catch_finished(player, &"line_lost")`; only the Fighting (Hooked) player gets `catch_cancelled`; the Waiting player gets no `catch_finished`.
- [ ] A player charging a cast gets `charge_cancelled`, and a thrown line gets `line_lost(player, &"left_kayak")`.

---

## Implementation Notes

*Derived from ADR-0003 Decision 8:*

- Drive the three players by slot (0, 1, 2) through the real Casting & Tangle and Bite Timing modules; fake only the parts that need a pond and a kayak.
- Assert step 1 has not started by registering a recording overnight step with Day, Night & Sleep.
- A bed overnight finds every line already Idle (the player left the kayak); this test covers midnight, the case that cuts a live catch.
- Re-read ADR-0003 and the Casting, Bite Timing and Day, Night & Sleep GDDs when unblocking.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Casting & Tangle and Bite Timing epics: the cancellation code itself
- Day, Night & Sleep epic: the midnight grace and the overnight steps

---

## Files

*The code and test files this story creates or changes. `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- tests/integration/event_hub/midnight_drift_off_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/event_hub/midnight_drift_off_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/event-hub/story-006-main-builds-event-hub.md`, and the overnight and line-cancel stories of the Day, Night & Sleep, Casting & Tangle and Bite Timing epics (not yet written)
- Unlocks: None
