# Story 006: Ambience beds and phase crossfade

> **Epic**: Audio
> **Status**: Ready — unblocked 2026-12-16: ADR-0014 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/audio.md` (rule 9, Formula 4)
**Requirement**: `TR-audio-003` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0014: Audio Buses and Cue Routing (Accepted; with ADR-0003 and ADR-0002, Accepted)
**ADR Decision Summary**: Phase beds are cue-table entries on the Ambient bus; `phase_changed` (ADR-0003) starts a crossfade on game time (ADR-0002), so a time stop holds the mix.
**ADR Version**: 2026-12-16 (ADR-0014); 2026-12-14 (ADR-0003); 2026-12-14 (ADR-0002)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0014 knowledge risk)
**Engine Notes**: None beyond ADR-0014's.

**Control Manifest Rules (this layer)**:
- Required: Audio reads settings in `setup()` and on `setting_changed`.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/audio.md`, scoped to this story:*

- [ ] **AC-12:** the Vertical Slice content has ambience sets for the shack interior, the home dock and Lil' Puffin' Pond, each with a bed for Dawn, Day, Dusk and Night.
- [ ] **AC-15:** with `phase_xfade_s` 20, Day to Dusk gives both gains 0.707 ±0.01 at 10 s and old 0, new 1 at 20 s, with `gain_old² + gain_new²` 1 ±0.01 at every sampled frame; game time stopped at 10 s for 5 s holds both at 0.707.
- [ ] **AC-16:** a second `phase_changed` mid-crossfade changes no bed's gain by more than 0.01 between frames, keeps the sum of squared gains at 1 ±0.01, and 20 s later only the newest bed plays at gain 1.

---

## Implementation Notes

*Derived from GDD rule 9 and Formula 4:*

- Equal-power fade over game time, not wall time.
- Bed assets are placeholders; AC-12 is a load check on the list.

---

## Out of Scope

- Story 005: spot sounds
- Story 008: the bed a Repack or overnight reveals on

---

## Files

- src/audio/ambience.gd
- data/audio/ambience_sets.json
- tests/unit/audio/audio_ambience_crossfade_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/audio/audio_ambience_crossfade_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/audio/story-003-cue-table-and-dispatch.md`
- Unlocks: `production/epics/audio/story-008-cover-audio.md`
