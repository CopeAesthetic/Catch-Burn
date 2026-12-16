# Story 011: YAK LOCKED muffle and refusal cue level check

> **Epic**: Audio
> **Status**: Ready — unblocked 2026-12-16: ADR-0014 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/audio.md` (rules 17, 18; Formulas 5, 6)
**Requirement**: `TR-audio-003` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0014: Audio Buses and Cue Routing (Accepted)
**ADR Decision Summary**: The muffle is an `AudioEffectLowPassFilter` on Ambient and Music only; the slider stays in `volume_db` and is never touched. Cue peak levels are checked by the load check.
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

- [ ] **AC-27:** when the local player becomes YAK LOCKED the low-pass on Ambient and Music reads 3742 Hz (±5 %) at 0.5 s and 700 Hz at 1.0 s with no filter on Sound effects, Voice or Phone & UI; when YAK LOCKED ends the filter is bypassed 1.0 s later.
- [ ] **AC-28:** with `fish_on` peaking at -3 dBFS the load check fails a refusal cue peaking at -8 dBFS and passes one at -9 dBFS; every shipped miss, escape, refusal and "nope" cue passes and each warning chime passes `warn_ok`.

---

## Implementation Notes

*Derived from GDD rules 17-18 and Formulas 5-6:*

- The sweep is Formula 5 over game time; sample at 0.5 s and 1.0 s on a stepped clock.
- Peak check reads the cue file's peak at load, not at play.

---

## Out of Scope

- Story 001: duck floor
- Co-op YAK LOCKED of another player (Multiplayer, Alpha)

---

## Files

- src/audio/yak_muffle.gd
- src/audio/cue_level_check.gd
- tests/unit/audio/audio_muffle_levels_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/audio/audio_muffle_levels_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/audio/story-001-bus-tree-and-ducks.md`, `story-003-cue-table-and-dispatch.md`
- Unlocks: None
