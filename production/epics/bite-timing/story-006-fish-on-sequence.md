# Story 006: FISH ON: the one-step sequence

> **Epic**: Bite Timing
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/bite-timing.md` (rule 6)
**Requirement**: `TR-bite-timing-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Bite Timing calls Casting's `bite_started(player)` directly (Casting is built earlier), emits `fish_bit(player)` (GDD name `fish_on`) through the hub for the HUD and Audio, and registers a `catch_in_progress` reporter with Day, Night & Sleep; the HUD reads the same query. Ordering obligations sit on the emitter.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Record call and event order in a shared `Array` in the test (lambdas capture locals by value).

**Control Manifest Rules (this layer)**:
- Required: Bite Timing registers its `catch_in_progress` reporter in `setup`; the catch chain follows ADR-0003 D2.
- Forbidden: Never use the GDD name `fish_on`; use `fish_bit`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/bite-timing.md`, scoped to this story:*

- [ ] **AC-6:** a wait reaching 0 produces, in that one step and in this order: `catch_in_progress` true, `bite_started` to the fake Casting, one request to the fake Fish Database, the window opened, `fish_bit` emitted; the state is Biting.
- [ ] *(rule 6)* the catch result returned by the Fish Database is held, not shown: no listener sees it before the hook is set.

---

## Implementation Notes

- The catch request fields and their sources are story 007's; here use a stub request and assert the call order only.
- A Fish Database that refuses the request is story 010's edge (AC-26).
- Debug builds assert the sequence index of each step.

---

## Out of Scope

- Story 007: what the request carries
- Story 008: the hook-set press

---

## Files

- src/bite_timing/bite_timing.gd
- tests/unit/bite_timing/bite_timing_fish_on_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/bite_timing/bite_timing_fish_on_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/bite-timing/story-001-landing-starts-a-wait.md`, `story-002-wait-on-game-time.md`; `production/epics/day-night-sleep/story-006-midnight-grace.md`
- Unlocks: `story-007-catch-request-from-published-values.md`, `story-008-hook-set-window.md`, `story-009-ending-a-catch.md` (in `production/epics/bite-timing/`)
