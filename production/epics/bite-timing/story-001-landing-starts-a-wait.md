# Story 001: A landing starts a wait

> **Epic**: Bite Timing
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/bite-timing.md` (rules 1, 2, 15)
**Requirement**: `TR-bite-timing-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (with ADR-0002 for the wait stream)
**ADR Decision Summary**: Casting reaches Bite Timing by the event `line_landed(player, point)`; Bite Timing calls Shade's `in_shade(point)` (a side-effect-free query on an earlier module) once, and announces `line_shade_checked(player, in_shade)`. The wait draws from the session's `wait` stream, separate from the `catch` stream. A stale message (a second landing, a reel-in with no wait) is ignored and logged in a debug build.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Listeners connect in `setup`; at most one wait or catch per player (per-slot state).

**Control Manifest Rules (this layer)**:
- Required: The catch chain follows ADR-0003 D2. Use the GDD-renamed signals (`line_shade_checked`, not `line_in_shade`).
- Forbidden: Never use the GDD names `fish_on`, `catch_over`, `line_in_shade`; never move state on a stale message.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/bite-timing.md`, scoped to this story:*

- [ ] **AC-1:** with a fake Casting, `line_landed(p, point)` makes the state Waiting and a fake Shade receives exactly one `in_shade(point)` call; the fake Shade's answer flipping mid-wait causes no further call and leaves the wait unchanged.
- [ ] **AC-2:** with a fixed seed, replaying the same landing draws an identical wait; `is_night` turning true mid-wait leaves the wait unchanged.
- [ ] **AC-12:** with a Waiting line, a second `line_landed` is ignored and the original wait continues; with an Idle line, `catch_resolved` or `line_reeled_in` changes nothing.

---

## Implementation Notes

*Derived from GDD rules 1–2:*

- In the step `line_landed` arrives: ask Shade `in_shade(point)` once, read `is_night` once, ask Gear for `bite_wait` and `sweet_spot_bonus` (resolved with this system's bases), compute Formula 1, draw Formula 2 (story 003), and publish `line_shade_checked`.
- Nothing during the wait changes it: not the sun, night starting, a smoke or Chill.
- Wait state is per-player private state, so it changes inside this module (not a `GameCommand`); the draw is a shared-state roll done through the host-side seam (story 005 / ADR-0002 D4).

---

## Out of Scope

- Story 002: running the wait on game time
- Story 003: Formulas 1 and 2
- Story 005: stream separation

---

## Files

- src/bite_timing/bite_timing.gd
- src/bite_timing/wait_state.gd
- tests/unit/bite_timing/bite_timing_landing_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/bite_timing/bite_timing_landing_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`; `production/epics/session-composition/story-001-session-players-and-stream-seeds.md`; the Shade Sweet Spots and Gear & Item Database epics (stories not yet created: use fakes)
- Unlocks: `story-002-wait-on-game-time.md`, `story-003-wait-formulas.md`, `story-006-fish-on-sequence.md` (in `production/epics/bite-timing/`)
