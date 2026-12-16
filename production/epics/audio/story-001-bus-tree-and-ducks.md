# Story 001: Bus tree, duck math and config check

> **Epic**: Audio
> **Status**: Ready — unblocked 2026-12-16: ADR-0014 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/audio.md` (rules 1-3, Formula 1)
**Requirement**: `TR-audio-001` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0014: Audio Buses and Cue Routing (Accepted; with ADR-0005, Accepted)
**ADR Decision Summary**: Audio builds its bus tree in code at setup, keeps the slider in each bus's `volume_db` and puts ducks in a per-bus `AudioEffectAmplify` and the muffle in an `AudioEffectLowPassFilter`, so a duck never overwrites a slider. Volume settings are read with `value(setting)` in `setup()` and on `setting_changed` (ADR-0005).
**ADR Version**: 2026-12-16 (ADR-0014); 2026-12-14 (ADR-0005)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0014 knowledge risk)
**Engine Notes**: ADR-0014: 4.7 `area_mask` default 0; `tap_back_pos` removed. The rest of the audio API is unchanged 4.4-4.7.

**Control Manifest Rules (this layer)**:
- Required: The HUD and Audio read `value(setting)` once in `setup()` and again on `setting_changed`.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/audio.md`, scoped to this story:*

- [ ] **AC-1:** the default layout has exactly five player buses under Master and two internal buses (SFX world, SFX cover, 0 dB) under Sound effects; every cue names one of the five; cover cues route to SFX cover and the rest to SFX world.
- [ ] **AC-2:** with Ambient at slider 80, the cover duck on then off reads -3.88, -21.88, -3.88 dB (each ±0.05) and the stored slider reads 80 throughout.
- [ ] **AC-3:** with Ambient at slider 0 any duck or the muffle leaves it muted; at slider 100 with cover, voice and critical ducks all on it reads -24.0 dB ±0.05 (the floor, not -28).
- [ ] **AC-4:** a config with `duck_floor_db` -12 and `cover_duck_db` -18 is refused by the load check, naming the rule.

---

## Implementation Notes

*Derived from GDD rules 1-3 and Formula 1:*

- Read levels from the `AudioServer` bus stages in tests; no sound files needed.
- Duck values come from data; assert the floor clamp, not a literal.

---

## Out of Scope

- Story 002: the voice duck envelope
- Story 003: the cue table

---

## Files

- src/audio/audio.gd
- src/audio/bus_tree.gd
- tests/unit/audio/audio_bus_tree_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/audio/audio_bus_tree_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/audio/story-002-voice-duck-and-moment-ducks.md`, `story-003-cue-table-and-dispatch.md`
