# Story 009: Overnight beds and cover cues (sleep, wake, blackout)

> **Epic**: Audio
> **Status**: Ready — unblocked 2026-12-16: ADR-0014 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/audio.md` (rule 14 cover cues)
**Requirement**: `TR-audio-004` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0014: Audio Buses and Cue Routing (Accepted; with ADR-0007 and ADR-0003, Accepted)
**ADR Decision Summary**: Sound effects splits into SFX world (ducked by covers) and SFX cover (never ducked by them); cover cues route to SFX cover. Overnight and blackout moments arrive from ADR-0007's handover and ADR-0003's `woke_in_bed`.
**ADR Version**: 2026-12-16 (ADR-0014); 2026-12-16 (ADR-0007); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0014 knowledge risk)
**Engine Notes**: None beyond ADR-0014's.

**Control Manifest Rules (this layer)**:
- Required: Audio reads settings in `setup()` and on `setting_changed`.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/audio.md`, scoped to this story:*

- [ ] **AC-23:** sleeping at 22:00 plays the shack interior's Night bed during Hold, has the Dawn bed at full gain on Reveal's first frame, and plays the sleep and wake cues with no cover duck on them.
- [ ] **AC-24:** the 10th beer's blackout plays its thud, snore loop and groan on SFX cover at cue level with no cover duck, while SFX world reads the -18 dB cover duck; with the Sound effects slider at 0 they are silent.

---

## Implementation Notes

*Derived from GDD rule 14:*

- Cover cues are flagged in the cue table (story 003); the router picks SFX cover from the flag.
- Assert levels from the bus stages as in story 001.

---

## Out of Scope

- Story 008: the cover duck itself

---

## Files

- src/audio/cover_cues.gd
- tests/integration/audio/audio_overnight_cues_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/audio/audio_overnight_cues_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/audio/story-008-cover-audio.md`
- Unlocks: None
