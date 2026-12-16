# Story 003: Context, time stop and dropped input

> **Epic**: Scene Flow & Loading
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (rules 6, 7 and 9)
**Requirement**: `TR-scene-flow-loading-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions (with ADR-0005 for contexts and ADR-0002 for time stops)
**ADR Decision Summary**: On acceptance, in the requester's own tick, Scene Flow calls `SettingsInput.set_context(&"cutscene_loading")` for a local player (which cancels holds and clears this frame's edges, so every module ticked later sees no press) and places `Session.stop_time(&"transition")` in solo. When Reveal completes, the context returns to Gameplay (Main Menu for the menu kind) and the stop is lifted. Scene Flow's own timers run on real `delta`, the one game-time module allowed to.
**ADR Version**: 2026-12-16 (ADR-0007); 2026-12-14 (ADR-0005, ADR-0002)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: None beyond ADR-0005's input notes.

**Control Manifest Rules (this layer)**:
- Required: Every context change goes through `set_context`, which cancels holds. Time stops are named (`&"transition"`). Scene Flow's cover timers run on real `delta`.
- Forbidden: Never use `SceneTree.paused` or `Engine.time_scale` to stop game time.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/scene-flow-loading.md`, scoped to this story:*

- [ ] **AC-3:** with `fish` pressed on the frame a transition is accepted, the context is Cutscene / Loading that frame before later modules read input, the `fish` press is dropped and held actions are cancelled; the context stays Cutscene / Loading while the fade up is above alpha 0 and becomes Gameplay on the frame alpha reaches 0.
- [ ] **AC-4:** with `time_of_day` 12.0 and a fake game-time meter at 50, a push-off, a climb-out and an overnight's Hold (fake owner, no steps) each leave both unchanged while they run (solo).
- [ ] **AC-15:** during any transition `move`, `look`, `phone`, `menu`, `fish` and `smoke` reach no system.

---

## Implementation Notes

*Derived from ADR-0007 point 7 and GDD rules 6, 7 and 9:*

- AC-3's "before input is read" holds because the requester calls `transition` in its own tick and later modules tick after it (ADR-0002 tick order); the test drives two fake modules in build order. The integration half with the real input loop runs with Settings & Input's real `SettingsInput`.
- A transition that starts from the Phone, Settings or Rebind Capture is a forced exit (Settings & Input rule 20, its story 019); Scene Flow just calls `set_context`.
- The co-op rule (whose transition stops the host clock) is GDD Open Question 4 and Multiplayer's; build solo only.
- `interact` as the live skip action is story 013 (Vertical Slice).

---

## Out of Scope

- Story 013: the skip hold
- Multiplayer (Alpha): per-player contexts and the co-op clock (AC-28)

---

## Files

- src/scene_flow/scene_flow.gd
- tests/unit/scene_flow/scene_flow_context_time_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/scene_flow/scene_flow_context_time_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/scene-flow-loading/story-002-transition-phases.md`; `production/epics/settings-input/story-007-context-exit-cancels-holds.md`; `production/epics/session-composition/story-003-game-time-and-time-stops.md`
- Unlocks: `production/epics/scene-flow-loading/story-009-boot-and-main-wiring.md`
