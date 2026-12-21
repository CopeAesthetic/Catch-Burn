# Story 005: Separate wait and catch streams, and player order

> **Epic**: Bite Timing
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/bite-timing.md` (rules 2, 16, 17)
**Requirement**: `TR-bite-timing-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: `Session.rng(stream)` returns a dedicated generator per named stream (`&"catch"`, `&"wait"`, `&"audio"` at MVP); the `catch` and `wait` streams are saved. Changes to shared state (catch and wait rolls) are `GameCommand`s the host runs, in player order; solo runs the handler synchronously.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Iterate players in slot order; never iterate a `Dictionary` and rely on its order across versions.

**Control Manifest Rules (this layer)**:
- Required: Fish DB `roll(request, Session.rng(&"catch"))` is the only fish roll; catch and wait rolls are `GameCommand`s.
- Forbidden: Never let a wait draw move the catch sequence, or the reverse.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/bite-timing.md`, scoped to this story:*

- [ ] **AC-13:** over 10,000 fixed-seed waits with a fake Fish Database returning a Common for half and a Legendary for half, the two groups get the same waits draw for draw; with the real Fish Database consuming the catch dice between landings, the sequence of waits for a fixed wait seed is unchanged; `chill_state` 0 versus 4, or `yak_locked` true, leaves the mean wait and the window unchanged.
- [ ] **AC-27:** two players reaching FISH ON in the same step each get their own request, window and outcome, taken in player order, so a fixed seed gives the same result every run, and one missing the hook-set leaves the other's catch unaffected; two lines landing in the same step draw their waits in player order, one draw each, and a fixed wait seed gives the same two waits every run.

---

## Implementation Notes

- A long wait never means a rare fish: the wait is drawn before and independently of the catch.
- Chill state, YAK LOCKED and Drunk never touch the wait or the window (YAK LOCKED harder fishing is Reel-in Needle's).
- The host-authority side of guests is story 014 (ADR-0015).

---

## Out of Scope

- Story 014: a guest's timing over a network

---

## Files

- src/bite_timing/bite_timing.gd
- tests/unit/bite_timing/bite_timing_streams_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/bite_timing/bite_timing_streams_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/bite-timing/story-003-wait-formulas.md`, `story-006-fish-on-sequence.md`; `production/epics/session-composition/story-004-game-command-request-seam.md`
- Unlocks: None
