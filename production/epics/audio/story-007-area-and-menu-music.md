# Story 007: Area music, menu and intro music

> **Epic**: Audio
> **Status**: Ready — unblocked 2026-12-16: ADR-0014 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/audio.md` (rules 12, 13, 21)
**Requirement**: `TR-audio-003` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0014: Audio Buses and Cue Routing (Accepted; with ADR-0007, Accepted)
**ADR Decision Summary**: Area music is a data slot per area on the Music bus; a slot with no file is a load-check warning and plays nothing. The menu and the intro are Scene Flow contexts (ADR-0007) that select what plays.
**ADR Version**: 2026-12-16 (ADR-0014); 2026-12-16 (ADR-0007)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0014 knowledge risk)
**Engine Notes**: None beyond ADR-0014's.

**Control Manifest Rules (this layer)**:
- Required: Audio reads settings in `setup()` and on `setting_changed`.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/audio.md`, scoped to this story:*

- [ ] **AC-18:** with North East's placeholder track, pushing off, climbing out and sleeping through an overnight never restarts its playback position; replacing the placeholder file at the same path with no code change plays the new file.
- [ ] **AC-19:** an area slot with no file is a load-check warning, not an error, and in that area the Music bus plays nothing while the ambience plays as normal.
- [ ] **AC-20:** at the main menu the Music bus is silent and the menu ambience plays; New Sesh's intro slot plays on Music from the first card; a skipped intro fades its music over `cover_fade_s` and plays no other cue.

---

## Implementation Notes

*Derived from GDD rules 12, 13 and 21:*

- The track lives for the area's life, across covers; only the duck changes its level.
- Intro music follows Main Menu & Intro's card and skip signals; do not read that epic's nodes.

---

## Out of Scope

- Story 008: cover ducks
- Main Menu & Intro epic: the intro itself

---

## Files

- src/audio/music.gd
- data/audio/area_music.json
- tests/integration/audio/audio_music_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/audio/audio_music_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/audio/story-003-cue-table-and-dispatch.md`
- Unlocks: None
