# Story 012: Push-off and climb-out cutscene covers

> **Epic**: Scene Flow & Loading
> **Status**: Blocked — BLOCKED: Vertical Slice scope. ADR-0007 point 8 builds fade-only covers at MVP; the push-off and climb-out cutscenes are specified there and built at the Vertical Slice, and their animation content doesn't exist yet. Unblock when the Vertical Slice sprint takes it up and the cutscene content has an owner.
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (rules 2 and 4, Formula 1)
**Requirement**: `TR-scene-flow-loading-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions
**ADR Decision Summary**: Cover is a cutscene then a fade, or just the fade. The push-off's cutscene is `pushoff_s` (4.0), the climb-out's `climbout_s` (2.5); both run on real time in `SceneFlow.tick`. A forced overnight stops the cutscene on its frame and fades from there.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Scene Flow's cover timers run on real `delta` in `SceneFlow.tick`.
- Forbidden: Never place a player outside a transition's Hold.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/scene-flow-loading.md`, scoped to this story:*

- [ ] **AC-16 (cutscene kinds):** push-off unskipped totals 4.8 s and climb-out 3.3 s (± 1 frame).
- [ ] **AC-40 (first part):** a push-off accepted on frame N has frame N as the first frame of Cover and of the cutscene.
- [ ] **AC-22 (cutscene part):** a forced overnight 2.0 s into the push-off's cutscene stops the cutscene on its frame and starts the fade from that frame.

---

## Implementation Notes

- AC-6 and AC-7 (the player's end state after a push-off or climb-out) are Player Controller's; this story covers only the cover's timing.

---

## Out of Scope

- Story 013: skipping the cutscene
- Player Controller epic: AC-6, AC-7

---

## Files

- src/scene_flow/scene_flow.gd
- tests/unit/scene_flow/scene_flow_cutscene_cover_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/scene_flow/scene_flow_cutscene_cover_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/scene-flow-loading/story-004-first-request-and-forced-overnight.md`, `story-006-knobs-and-fade-timing.md`; the cutscene content (no owner yet)
- Unlocks: `production/epics/scene-flow-loading/story-013-skip-hold.md`
