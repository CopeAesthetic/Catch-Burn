# Story 002: The wait runs on game time and leaks nothing

> **Epic**: Bite Timing
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/bite-timing.md` (rules 3, 4, 5)
**Requirement**: `TR-bite-timing-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: Every timer on game time reads `Session.game_dt(delta, player)`, never raw `delta`; `game_dt` returns 0 while any time stop applies (the solo pause is the `&"settings"` stop; co-op never pauses). `Main._process` calls each module's `tick(delta)` in build order.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Never use `SceneTree.paused` or `Engine.time_scale` to stop game time.

**Control Manifest Rules (this layer)**:
- Required: Game-time timers use `Session.game_dt`; the module implements `tick`, not `_process`.
- Forbidden: Never emit `catch_finished` for a wait that ends silently.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/bite-timing.md`, scoped to this story:*

- [ ] **AC-3:** with a wait of 3.0 s left, `game_time_paused` true for 10 s leaves 3.0 s when it clears; the same with a hook-set window of 1.0 s left.
- [ ] **AC-4:** with a Waiting line, no catch request has been sent, no flag has been read, and no signal other than `line_shade_checked` has been emitted since landing.
- [ ] **AC-5:** with a Waiting line, `line_reeled_in` makes the state Idle and produces no request, `catch_finished`, `catch_ended` or flag report.

---

## Implementation Notes

- Reeling in early ends the wait at once: nothing rolled, reported or touched. That is how a player moves to better shade; the wait is not a catch.
- Nothing about the wait's length or the fish may be published before FISH ON, so the bobber has no tell.

---

## Out of Scope

- Story 006: FISH ON itself

---

## Files

- src/bite_timing/bite_timing.gd
- tests/unit/bite_timing/bite_timing_wait_time_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/bite_timing/bite_timing_wait_time_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/bite-timing/story-001-landing-starts-a-wait.md`; `production/epics/session-composition/story-003-game-time-and-time-stops.md`
- Unlocks: None
