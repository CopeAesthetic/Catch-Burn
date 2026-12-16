# Story 008: Cover audio: cover duck, Repack bed and Reveal start

> **Epic**: Audio
> **Status**: Blocked — BLOCKED: ADR-0014 is Proposed — accept it with `/architecture-decision accept ADR-0014` once decided; ADR-0013 is Proposed — accept it with `/architecture-decision accept ADR-0013` once decided
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/audio.md` (rules 11, 14)
**Requirement**: `TR-audio-004` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0014: Audio Buses and Cue Routing (Proposed; with ADR-0013, Proposed, and ADR-0007, Accepted)
**ADR Decision Summary**: Cover audio is driven by a new `transition_phase_changed` event from Scene Flow; the cover duck is a -18 dB offset on Ambient, Music and SFX world within `cover_fade_s`. ADR-0013's loading card and `set_target` let a Repack pick the saved area's bed before the level exists.
**ADR Version**: 2026-12-16 (ADR-0014); 2026-12-16 (ADR-0013); 2026-12-16 (ADR-0007)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (ADR-0013 knowledge risk); ADR-0014 MEDIUM
**Engine Notes**: ADR-0013: two live scenes at once is unmeasured on min-spec.

**Control Manifest Rules (this layer)**:
- Required: Audio reads settings in `setup()` and on `setting_changed`.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/audio.md`, scoped to this story:*

- [ ] **AC-21:** in World state a push-off's cutscene ducks no bus; when its fade begins Ambient, Music and SFX world each reach a -18 dB duck within 0.4 s (±1 frame) while SFX cover, Voice and Phone & UI are unchanged; when Reveal's fade ends all three are back at slider level.
- [ ] **AC-22:** a Repack of a save at Lil' Puffin' Pond in Day plays that set's Day bed on Ambient under the cover duck while the loading screen shows.
- [ ] **AC-17:** a save made at 19:30 (Dusk) has the Dusk bed at full gain on Reveal's first frame with no other bed playing.

---

## Implementation Notes

*Derived from GDD rules 11 and 14:*

- React only to `transition_phase_changed`; never read Scene Flow internals.
- The Dusk-at-Reveal case needs the bed chosen from the target's saved time, not from a crossfade.

---

## Out of Scope

- Story 009: the overnight and blackout cover cues
- Story 006: crossfade math

---

## Files

- src/audio/cover_audio.gd
- tests/integration/audio/audio_cover_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/audio/audio_cover_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/audio/story-006-ambience-beds-and-crossfade.md`, `story-001-bus-tree-and-ducks.md`
- Unlocks: `production/epics/audio/story-009-overnight-and-blackout-cues.md`
