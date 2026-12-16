# Story 005: Ambience spot sounds, gaps and placement

> **Epic**: Audio
> **Status**: Ready — unblocked 2026-12-16: ADR-0014 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/audio.md` (rules 8, 10, Formula 3)
**Requirement**: `TR-audio-003` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0014: Audio Buses and Cue Routing (Accepted; with ADR-0002, Accepted)
**ADR Decision Summary**: Spot-sound gaps and variant picks come from `Session.rng(&"audio")` (ADR-0002), so a fixed seed gives a fixed sequence; players are pre-built in the pool.
**ADR Version**: 2026-12-16 (ADR-0014); 2026-12-14 (ADR-0002)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0014 knowledge risk)
**Engine Notes**: Left-right balance is tested on a 3D-positioned player; 4.7 `area_mask` default is 0.

**Control Manifest Rules (this layer)**:
- Required: Audio reads settings in `setup()` and on `setting_changed`.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/audio.md`, scoped to this story:*

- [ ] **AC-13:** with a fixed seed and defaults 1000 gaps are each in [10, 35) s with mean 22.5 ±1.0 s; with min = max = 10 every gap is 10 s.
- [ ] **AC-37:** with sets A (all phases), B (all phases) and C (Night only) in Day over 100 fires only A and B play, never the same twice in a row, with exactly one spot timer per set; a phase allowing none plays nothing and draws a new gap.
- [ ] **AC-14:** a spot sound due in 1 s plays nothing once a Cover's fade begins, until Reveal.
- [ ] **AC-11:** solo on the pond, the cast cues are centred and the loon's left-right balance reverses when the player turns 180 degrees.

---

## Implementation Notes

*Derived from GDD rules 8 and 10, Formula 3:*

- Gap draw is one pure function of the seeded stream; test it without a scene.
- Cover pause comes from story 008's cover state.

---

## Out of Scope

- Story 006: the ambience beds
- Story 008: cover state and ducks

---

## Files

- src/audio/spot_sounds.gd
- tests/integration/audio/audio_spot_sounds_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/audio/audio_spot_sounds_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/audio/story-003-cue-table-and-dispatch.md`
- Unlocks: None
