# Story 002: Transition phases, release and the Hold minimum

> **Epic**: Scene Flow & Loading
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (rules 1–3 and 5, States and Transitions)
**Requirement**: `TR-scene-flow-loading-001`, `TR-scene-flow-loading-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions
**ADR Decision Summary**: `SceneFlow.transition(req: TransitionRequest) -> bool`, per player. `TransitionRequest` is a `RefCounted` of plain values (`kind`, `player`, `target_area`, `entry`) plus `on_hold(player)` and `on_ended(player, outcome)`. `on_hold` is called once on the first frame of Hold, behind a fully black screen. The owner calls `release(player, ok)` when done. Reveal begins no earlier than the next rendered frame after both `release` and the Hold minimum (`Engine.get_process_frames()` guards the black frame). When Reveal completes, `on_ended(player, &"ok")` runs, then `transition_finished(player, kind, true)` is announced. Scene Flow holds the Callables only for the transition's life and never places, saves or decides the owner is done.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: `Engine.get_process_frames()` counts rendered frames for the black-frame guard. Cover runs on real `delta`.

**Control Manifest Rules (this layer)**:
- Required: A transition is `SceneFlow.transition(TransitionRequest)`. The owner places as its last act before `release(player)`, only inside Hold. Scene Flow's cover timers run on real `delta` in `SceneFlow.tick`.
- Forbidden: Scene Flow never places a player, writes a save or decides an owner's work is done. Never place a player outside a transition's Hold.
- Guardrail: Scene Flow's tick is a few comparisons and one alpha per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/scene-flow-loading.md`, scoped to this story:*

- [ ] **AC-1:** with a fake owner, an accepted request runs Idle, Cover, Hold, Reveal, Idle in that order with none skipped, and `on_hold` is called only while the state is Hold.
- [ ] **AC-2 (with a fake Hold minimum):** with `hold_min_s` 1.5 and a release 0.3 s into Hold, Reveal starts 1.5 s into Hold; a release at 2.4 s starts Reveal at 2.4 s. A `release` called during Cover waits for Hold.
- [ ] **AC-5 (push-off part):** the fake owner's first `place` or state change arrives while the state is Hold and not before alpha 1; at least one fully black frame is rendered before Reveal even with `owner_s` 0.
- [ ] `state(player)` reports `&"idle"`, `&"cover"`, `&"hold"`, `&"reveal"`; `on_ended(player, &"ok")` runs before `transition_finished(player, kind, true)` is announced.

---

## Implementation Notes

*Derived from ADR-0007 points 6–7 and GDD rules 1–3:*

- One state record per player slot (`Session.players()`); the cover alpha follows the local player.
- At MVP the Hold minimum is 0 for every built kind; `load_min_s` applies to Repack and Travel (stories 014 and 016). Keep the minimum a parameter so AC-2 runs now with a fake.
- Never keep a reference to the owner object, only the Callables, cleared when the transition ends.
- Failed is story 014; Aborted is story 005.

---

## Out of Scope

- Story 003: context and time stop
- Story 004: second requests and the forced overnight
- Story 005: the watchdog

---

## Files

- src/scene_flow/scene_flow.gd
- src/scene_flow/transition_request.gd
- tests/unit/scene_flow/scene_flow_phases_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/scene_flow/scene_flow_phases_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/scene-flow-loading/story-001-cover-layer-and-fade.md`; `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`
- Unlocks: `story-003-context-time-and-input.md`, `story-004-first-request-and-forced-overnight.md`, `story-005-hold-watchdog.md` (in `production/epics/scene-flow-loading/`)
