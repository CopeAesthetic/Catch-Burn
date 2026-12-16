# Story 004: Voice pool, priority and gap limits

> **Epic**: Audio
> **Status**: Ready — unblocked 2026-12-16: ADR-0014 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/audio.md` (rules 6, 7)
**Requirement**: `TR-audio-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0014: Audio Buses and Cue Routing (Accepted)
**ADR Decision Summary**: Every sound plays through a fixed pool of pre-built players (default 32 voices); nothing is created per cue.
**ADR Version**: 2026-12-16 (ADR-0014)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0014 knowledge risk)
**Engine Notes**: None beyond ADR-0014's.

**Control Manifest Rules (this layer)**:
- Required: Audio reads settings in `setup()` and on `setting_changed`.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/audio.md`, scoped to this story:*

- [ ] **AC-8:** with `voice_pool_size` 4 and four Low cues playing, `fish_on` plays and the oldest Low cue stops; with four Normal cues playing, a requested Low cue does not play and the four continue.
- [ ] **AC-9:** `target_gained`'s 0.1 s gap makes it play at 0 and 0.12 s but not at 0.05 s.
- [ ] **AC-10:** in any test scene the playing voice count never exceeds `voice_pool_size`.

---

## Implementation Notes

*Derived from GDD rules 6 and 7:*

- Priority steal order is data (Low, Normal, High, Critical); oldest of the lowest class goes first.
- Use a stepped clock for the gap test.

---

## Out of Scope

- Story 003: the cue table
- Story 005: spot-sound gaps (Formula 3)

---

## Files

- src/audio/voice_pool.gd
- tests/unit/audio/audio_voice_pool_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/audio/audio_voice_pool_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/audio/story-003-cue-table-and-dispatch.md`
- Unlocks: None
