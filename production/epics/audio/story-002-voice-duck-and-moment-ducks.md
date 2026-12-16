# Story 002: Voice duck envelope and moment ducks

> **Epic**: Audio
> **Status**: Ready — unblocked 2026-12-16: ADR-0014 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/audio.md` (rules 15, 16; Formula 2)
**Requirement**: `TR-audio-003` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0014: Audio Buses and Cue Routing (Accepted)
**ADR Decision Summary**: Ducks live in a per-bus `AudioEffectAmplify` and never overwrite the slider; the mix stays in the bus tree story 001 builds.
**ADR Version**: 2026-12-16 (ADR-0014)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0014 knowledge risk)
**Engine Notes**: None beyond ADR-0014's.

**Control Manifest Rules (this layer)**:
- Required: The HUD and Audio read `value(setting)` once in `setup()` and again on `setting_changed`.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/audio.md`, scoped to this story:*

- [ ] **AC-5:** at the defaults a voice duck turns on to -3.0 dB at 0.04 s and -6.0 dB at 0.08 s (±0.1), turns off to -3.0 at 0.25 s and 0 at 0.5 s, and turned on again 0.2 s into the release it starts at -3.6 dB and reaches -6.0 dB 0.08 s later with no frame at 0.
- [ ] **AC-25:** at the default sliders a quip drops Ambient, Music, SFX world and SFX cover 6 dB (±0.1); `fish_on` drops Ambient and Music 4 dB and leaves SFX world and SFX cover unchanged.
- [ ] **AC-33:** with the Voice slider at 0 a quip ducks none of Ambient, Music, SFX world or SFX cover.

---

## Implementation Notes

*Derived from GDD rules 15-16 and Formula 2:*

- Step the envelope on a test clock; sample per frame.
- The duck follows the voice actually playing, not the quip being scheduled.

---

## Out of Scope

- Story 001: duck floor and cover duck
- Story 010: the announcer cue itself

---

## Files

- src/audio/duck_envelope.gd
- tests/integration/audio/audio_moment_ducks_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/audio/audio_moment_ducks_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/audio/story-001-bus-tree-and-ducks.md`
- Unlocks: `production/epics/audio/story-010-announcer-voice.md`
