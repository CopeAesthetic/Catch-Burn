# Story 012: Pause, focus mute and slider preview limit

> **Epic**: Audio
> **Status**: Ready — unblocked 2026-12-16: ADR-0014 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/audio.md` (rules 19, 20)
**Requirement**: `TR-audio-001` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0014: Audio Buses and Cue Routing (Accepted; with ADR-0005, Accepted)
**ADR Decision Summary**: Volume and the focus-mute setting come from ADR-0005's settings file read with `value(setting)` in `setup()` and on `setting_changed`; the slider preview plays on its own bus and is rate-limited.
**ADR Version**: 2026-12-16 (ADR-0014); 2026-12-14 (ADR-0005)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0014 knowledge risk)
**Engine Notes**: Window focus events differ per platform; verify on Mac and Windows.

**Control Manifest Rules (this layer)**:
- Required: The HUD and Audio read `value(setting)` once in `setup()` and again on `setting_changed`.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/audio.md`, scoped to this story:*

- [ ] **AC-29:** solo in a fight with the reel-tick loop playing, opening Settings pauses the loop while ambience and music keep playing, and closing it resumes the loop from where it paused.
- [ ] **AC-30:** with "Mute when the window loses focus" on, Master is muted on the frame focus is lost and unmuted on the frame it returns; with it off Master is never muted by focus. *The co-op run waits on Multiplayer (Alpha); the solo run is in scope.*
- [ ] **AC-31:** dragging the Ambient slider continuously for 1 s plays the Ambient sample on the Ambient bus no more than 7 times.

---

## Implementation Notes

*Derived from GDD rules 19 and 20:*

- Pause only the reel-tick loop, not the buses.
- Drive focus from the window's focus notification through a seam the test can fire.

---

## Out of Scope

- Settings & Input epic: the sliders and screen
- Co-op half of AC-30 (Multiplayer, Alpha)

---

## Files

- src/audio/pause_focus.gd
- tests/integration/audio/audio_pause_focus_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/audio/audio_pause_focus_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/audio/story-001-bus-tree-and-ducks.md`
- Unlocks: None
