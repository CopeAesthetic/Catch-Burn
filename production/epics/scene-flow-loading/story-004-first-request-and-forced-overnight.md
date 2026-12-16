# Story 004: First request wins and the forced overnight

> **Epic**: Scene Flow & Loading
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (rule 15, Formula 3)
**Requirement**: `TR-scene-flow-loading-001`, `TR-scene-flow-loading-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions (with ADR-0003 for `transition_finished`)
**ADR Decision Summary**: One transition per player; `transition` returns `false` for a second request, and the first is unaffected. Every transition announces `transition_finished(player, kind, ok)` when it returns to Idle, so a refused requester asks again then. A forced kind (`&"overnight"`) arriving during a push-off or climb-out **Cover** cancels it (`on_ended(&"cancelled")`, no `transition_finished` for it) and starts its own fade from the live alpha; in that Hold or Reveal it is refused.
**ADR Version**: 2026-12-16 (ADR-0007); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Emitters call `announce_<signal>(...)`; outcomes are `StringName` from the closed list (`&"ok"`, `&"failed"`, `&"aborted"`, `&"cancelled"`).
- Forbidden: Never call `emit` on the hub's signal directly.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/scene-flow-loading.md`, scoped to this story:*

- [ ] **AC-21:** a second request for the same player while one runs is refused and the first is unaffected; `transition_finished(player, kind, ok)` is announced once when the first returns to Idle, and a refused requester that asks again then is accepted.
- [ ] **AC-22 (logic, fade-only):** a fake overnight request during a push-off's Cover cancels it: the push-off's owner gets `on_ended(&"cancelled")`, the push-off announces no `transition_finished`, the overnight's fade starts from the live alpha, and the overnight announces its own `transition_finished` at Idle. A forced request in the push-off's Hold or Reveal is refused.
- [ ] **AC-17 (forced part):** the forced fade starts from the alpha shown on that frame, with no jump.
- [ ] A forced overnight accepted on the same frame as a push-off (a same-frame race, ADR-0007 Risks) ends with the overnight running and the push-off cancelled.

---

## Implementation Notes

*Derived from ADR-0007 point 7 and GDD rule 15:*

- At MVP the push-off and climb-out Covers are fades, so "the cutscene stops on its frame" applies only once story 012 adds the cutscenes; the fade-from-live-alpha rule covers both.
- The menu kind is never forced over an overnight (GDD rule 15); no code path needs to handle it.
- The integration half of AC-22 (the player wakes on foot in the bed, the kayak at its berth, the push-off doesn't resume) waits on Multiplayer with AC-28.

---

## Out of Scope

- Story 012: cutscene covers
- Multiplayer (Alpha): AC-22's integration half, AC-28

---

## Files

- src/scene_flow/scene_flow.gd
- tests/unit/scene_flow/scene_flow_priority_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/scene_flow/scene_flow_priority_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/scene-flow-loading/story-002-transition-phases.md`
- Unlocks: `production/epics/scene-flow-loading/story-010-overnight-through-scene-flow.md`
