# Story 013: Skip hold

> **Epic**: Scene Flow & Loading
> **Status**: Blocked — BLOCKED: Vertical Slice scope. ADR-0007 point 8 specifies the skip hold and builds it at the Vertical Slice, with the cutscenes it skips (story 012). Unblock with story 012.
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (rule 8, Formula 2)
**Requirement**: `TR-scene-flow-loading-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions (with ADR-0005 for `interact` in Cutscene / Loading)
**ADR Decision Summary**: During a skippable Cover the only live action is `interact`. Holding it for `skip_hold_s` (Formula 2) jumps the cutscene to its last frame and starts the fade. A hold carried in from before the context change was cancelled, so a fresh press is needed. The progress ring is drawn on the cover layer.
**ADR Version**: 2026-12-16 (ADR-0007); 2026-12-14 (ADR-0005)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Scene Flow's timers run on real `delta`. Read actions only through Settings & Input.
- Forbidden: Never read `Input` directly.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/scene-flow-loading.md`, scoped to this story:*

- [ ] **AC-12:** 0.5 s into a push-off, a fresh `interact` held 0.3 s gives `skip_progress` 0.5; released at 0.4 s, `held_s` is 0 and nothing is skipped; held 0.6 s, the cutscene jumps to its last frame, the fade starts, and the natural end never also fires.
- [ ] **AC-13:** `interact` held from the press that started the trip and never released lets the 4.0 s cutscene play to its end; a release and a new press count from 0.
- [ ] **AC-34:** a Start intro marked skippable is skipped by the same 0.6 s hold; one marked not skippable shows no ring and `interact` does nothing.
- [ ] **AC-40 (ring):** a fresh `interact` in a skippable cutscene shows the ring on the press's first frame; holding `interact` during a fade, a loading screen, a black Hold or Reveal does nothing (AC-14, second part).

---

## Implementation Notes

- `skip_progress = clamp(held_s / skip_hold_s, 0, 1)`; the skip fires on the frame it reaches 1.
- GDD Open Question 8 ("always skip" setting) is an accessibility choice, not needed here.
- The ring's look waits on ADR-0011.

---

## Out of Scope

- Main Menu & Intro epic: which intros are skippable

---

## Files

- src/scene_flow/scene_flow.gd
- tests/unit/scene_flow/scene_flow_skip_hold_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/scene_flow/scene_flow_skip_hold_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/scene-flow-loading/story-012-cutscene-covers.md`
- Unlocks: None
