# Story 009: Reeling in early, Busy and Recovering

> **Epic**: Casting & Tangle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/casting-tangle.md` (rules 8, 9)
**Requirement**: `TR-casting-tangle-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Casting to Bite Timing is the event `line_reeled_in(player)` (and `line_landed`, `line_lost`); Bite Timing to Casting is the direct calls `bite_started(player)` and `catch_ended(player)`, both made on a module built earlier (Casting). A stale call on an Idle line is ignored and logged in a debug build.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: The catch chain follows ADR-0003 D2 (events one way, calls the other).
- Forbidden: Never move state on a stale message.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/casting-tangle.md`, scoped to this story:*

- [ ] **AC-19:** with a Waiting line, `fish` raises `line_reeled_in` once, a fake Bite Timing is told, and the line is Recovering; with a Busy line, `fish` changes and raises nothing; a press and `bite_started` in the same step leave the line Busy with no reel-in raised.
- [ ] **AC-20:** with a Busy line, `catch_ended` makes the line Recovering and Idle 0.4 s later, and a `fish` press during Recovering is ignored and does not start a charge after it; with an Idle line, `bite_started` or `catch_ended` changes nothing and a debug build logs it.

---

## Implementation Notes

- Waiting is where a press pulls the line in; `bite_started` makes it Busy and this module stops reading `fish` (the hook-set belongs to Bite Timing). If a press and `bite_started` arrive in the same step the bite is first and the press is the hook-set.
- `catch_ended` is not sent after `line_lost`, when the line is already Idle.

---

## Out of Scope

- Bite Timing epic: the hook-set and the end of the catch

---

## Files

- src/casting_tangle/casting_tangle.gd
- tests/unit/casting_tangle/casting_tangle_reel_in_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/casting_tangle/casting_tangle_reel_in_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/casting-tangle/story-004-flight-and-water-test.md`
- Unlocks: None
