# Story 005: Hold watchdog and the Aborted outcome

> **Epic**: Scene Flow & Loading
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (rule 14, the watchdog for non-load kinds)
**Requirement**: `TR-scene-flow-loading-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions
**ADR Decision Summary**: The watchdog measures Hold in wall-clock time (`Time.get_ticks_msec()`), because the engine caps `delta` after a stall. A non-load kind's Hold past `hold_cap_s` is **Aborted**: revealed in place, logged, `on_ended(player, &"aborted")`, `transition_finished(player, kind, false)`, no message. Scene Flow rolls nothing back.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: Verified on 4.7.2: `_process` delta is capped after a stall (0.136 s after an 800 ms stall), so summed `delta` undercounts.

**Control Manifest Rules (this layer)**:
- Required: The hold watchdog uses `Time.get_ticks_msec()`.
- Forbidden: Never measure the watchdog with summed `delta`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/scene-flow-loading.md`, scoped to this story:*

- [ ] **AC-20 (non-load part):** a push-off, climb-out or overnight owner that never releases is Aborted at `hold_cap_s` (60 s): the screen is revealed where the player was, an error is logged, `on_ended(player, &"aborted")` runs, `transition_finished(player, kind, false)` is announced, and no message shows.
- [ ] The Aborted fade up takes one `cover_fade_s`, and the context returns to Gameplay when it completes.
- [ ] The watchdog counts wall-clock time: a test with an injected millisecond clock that jumps 61 s in one frame aborts on that frame.

---

## Implementation Notes

- Inject the millisecond clock (a `Callable` defaulting to `Time.get_ticks_msec`) so the test is deterministic.
- What Day, Night & Sleep does on `&"aborted"` is its story 013 (blocked on its GDD Open Question 13).
- Load kinds go to Failed instead (story 014).

---

## Out of Scope

- Story 014: Failed for load kinds
- Day, Night & Sleep story 013: the owner's response to an aborted overnight

---

## Files

- src/scene_flow/scene_flow.gd
- tests/unit/scene_flow/scene_flow_watchdog_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/scene_flow/scene_flow_watchdog_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/scene-flow-loading/story-002-transition-phases.md`
- Unlocks: `production/epics/day-night-sleep/story-013-aborted-overnight.md`
