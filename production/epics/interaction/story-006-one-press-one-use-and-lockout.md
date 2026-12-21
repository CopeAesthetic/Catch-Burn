# Story 006: One press, one use; refusals and the lockout (Formula 2)

> **Epic**: Interaction (E)
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/interaction.md` (rules 10 to 12; Formula 2)
**Requirement**: `TR-interaction-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0003 for events)
**ADR Decision Summary**: `query` and `use` are routed to the object's owner; a use that changes shared state is a `GameCommand` through `Session.request`. `use_refused` is raised through the Event Hub with plain values. The lockout is on a stepped game clock, not wall time.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: A change to shared state is a `GameCommand` through `Session.request`; the sender reacts to the resulting event.
- Forbidden: Never read a use's result from the call; never use a wall-clock timer for the lockout.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/interaction.md`, scoped to this story:*

- [ ] **AC-11:** with a usable target, `interact` pressed once and held for 2 s sends exactly one `use(player, id)` and none on release.
- [ ] **AC-12:** with a target the stub owner reports not usable, a press sends no `use`, raises one `use_refused` event, and leaves the camera and the state unchanged.
- [ ] **AC-13:** with `use_lockout_s` 0.25 and a use at 10.00 s, presses at 10.10 s and 10.24 s are dropped with no event and the one at 10.25 s is sent; `use_lockout_s` 0 sends all; the lockout is per object (a Tackle Box press at 10.05 s after a bed use is sent); "Get up" shares the `bed` key (dropped at 10.10 s, sent at 10.30 s) and "Get out" uses `kayak_get_out`. The test uses a stepped clock so the 0.25 s edge is exact.

---

## Implementation Notes

- Lockout is per player and per object `id`.
- The press is spent: no other system sees it (the Settings & Input press is consumed).
- A press at the same frame as a `place` is story 005's.

---

## Out of Scope

- What a use does (the owner's)

---

## Files

- src/interaction/interaction.gd
- src/interaction/use_lockout.gd
- tests/unit/interaction/interaction_use_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/interaction/interaction_use_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interaction/story-005-contexts-and-suspension.md`, `story-007-owner-answers-and-states.md`, `production/epics/session-composition/story-004-game-command-request-seam.md`
- Unlocks: `story-010-main-wiring-and-registrations.md`
