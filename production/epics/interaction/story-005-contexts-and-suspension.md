# Story 005: Contexts, suspension and held presses

> **Epic**: Interaction (E)
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/interaction.md` (rules 2, 13; States and Transitions)
**Requirement**: `TR-interaction-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0006: Kayak Body and Player Physics (with ADR-0005 for contexts)
**ADR Decision Summary**: Interaction's `physics_tick` runs in Gameplay only. Input is read through `held`/`axis`/`pressed` of Settings & Input (ADR-0005); a binding held when Gameplay begins does not count as pressed. Player Controller's state is read through `state(player)`.
**ADR Version**: 2026-12-16 (ADR-0006); 2026-12-14 (ADR-0005)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (Jolt default since 4.6)
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Interaction is live in Gameplay only; read input through the Settings & Input interface.
- Forbidden: Never queue a press that arrives when Interaction is not live.
- Guardrail: ≤ 0.1 ms per local player per step.

---

## Acceptance Criteria

*From GDD `design/gdd/interaction.md`, scoped to this story:*

- [ ] **AC-9:** with a prompt showing, opening the phone (then Settings, then a Cutscene / Loading context, in separate runs) makes the state Suspended the same step, clears the target and sends no `use` on a press; Player Controller entering Boarding, Disembarking or Capsized does the same.
- [ ] **AC-10:** with `interact` held while the phone closes on a usable object in view, no `use` is sent when Gameplay begins; releasing and pressing again sends exactly one.
- [ ] **AC-14:** a press and a `place` in the same frame send no `use`; the kayak's `use` that starts Boarding makes the next step Suspended and a second press sends nothing.
- [ ] **AC-21:** a player walking at 2.5 m/s with a prompt showing has the same body speed and camera as with no prompt.

---

## Implementation Notes

- Suspended to Idle when Gameplay is live again and the state is On foot, Kayak or In Bed.
- Interaction never moves the player or the camera (rule 13): it holds no reference to either node.
- Fake contexts and Player Controller states drive the test.

---

## Out of Scope

- Story 006: the lockout

---

## Files

- src/interaction/interaction.gd
- tests/integration/interaction/interaction_contexts_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/interaction/interaction_contexts_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interaction/story-001-sphere-cast-and-reach.md`, `production/epics/settings-input/story-006-seven-contexts.md`, `production/epics/player-controller/story-019-published-state-and-footsteps.md`
- Unlocks: `story-006-one-press-one-use-and-lockout.md`
