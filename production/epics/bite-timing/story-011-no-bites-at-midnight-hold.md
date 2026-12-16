# Story 011: No new bites while the clock is held at 24:00

> **Epic**: Bite Timing
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/bite-timing.md` (rule 14)
**Requirement**: `TR-bite-timing-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `catch_in_progress` is a reporter Bite Timing registers with Day, Night & Sleep; the midnight drift-off waits while any player reports true, up to the grace. ADR-0003 does not state "no new bites at 24:00" (the epic's partial coverage): this story fixes it from the GDD (owner decision 2026-11-22; answers Day, Night & Sleep Open Question 12).
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Read `time_of_day` from Day, Night & Sleep (a query on an earlier module); compare with `>= 24.0` using the same constant that module publishes.

**Control Manifest Rules (this layer)**:
- Required: Waits freeze (not cancel) while the clock is held; a catch already past FISH ON goes on.
- Forbidden: Never let a bite on one co-op player's line stretch the midnight hold.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/bite-timing.md`, scoped to this story:*

- [ ] **AC-11:** with A Hooked and B Waiting with 0.5 s left, the fake clock reaching 24.0 means B never reaches FISH ON while the clock is held and B's `catch_in_progress` stays false; when A's catch ends, B is still Waiting with 0.5 s left and no `catch_in_progress` is true, so the fake Day, Night & Sleep's drift-off condition holds.
- [ ] **AC-28:** a Waiting line whose wait reaches 0 in the same step the fake clock reaches 24.0 has no FISH ON, no request, no `bite_started`, `catch_in_progress` false and the line Waiting with its wait frozen; had the wait reached 0 one step earlier, FISH ON happened and `catch_in_progress` is true when the clock reaches 24.0.

---

## Implementation Notes

- The drift-off then cancels every line (Casting rule 12, ADR-0003 D8): the frozen wait ends silently via `line_lost` (story 009).
- Order within a step: check the clock first, then expire waits, so AC-28's same-step case freezes.

---

## Out of Scope

- Day, Night & Sleep epic: the grace and the drift-off

---

## Files

- src/bite_timing/bite_timing.gd
- tests/unit/bite_timing/bite_timing_midnight_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/bite_timing/bite_timing_midnight_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/bite-timing/story-006-fish-on-sequence.md`, `story-009-ending-a-catch.md`; `production/epics/day-night-sleep/story-006-midnight-grace.md`
- Unlocks: None
