# Story 010: Announcer voice on the catch banner

> **Epic**: Audio
> **Status**: Ready — unblocked 2026-12-16: ADR-0014 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/audio.md` (rule 16; Edge Cases)
**Requirement**: `TR-audio-003` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0014: Audio Buses and Cue Routing (Accepted; with ADR-0003, Accepted)
**ADR Decision Summary**: A quip is a cue on the Voice bus chosen by line id from the cue table; a missing recording plays nothing while the banner shows text. Banner and context events come through the event hub (ADR-0003).
**ADR Version**: 2026-12-16 (ADR-0014); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0014 knowledge risk)
**Engine Notes**: None beyond ADR-0014's.

**Control Manifest Rules (this layer)**:
- Required: Audio reads settings in `setup()` and on `setting_changed`.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/audio.md`, scoped to this story:*

- [ ] **AC-26:** a banner whose line id has a recording starts it on Voice 0.6 s later (±1 frame); a line id with no recording plays nothing and the banner shows its quip as text; a second banner's quip stops the first.
- [ ] **AC-36:** a quip playing when the Cutscene / Loading context starts (a climb-out's cutscene start, and separately an overnight's Cover fade) falls to silence over `cover_fade_s` (0.4 s ±1 frame) and the voice duck releases; a banner the HUD kept over the overnight starts its quip from the beginning `quip_delay_s` after the banner starts, once shown after the wake.

---

## Implementation Notes

*Derived from GDD rule 16:*

- The voice duck is story 002's; this story only starts and stops the quip.
- Recordings are placeholders; absence is the common case until voice work lands.

---

## Out of Scope

- Story 002: duck levels
- HUD & Catch Banner epic: the banner itself

---

## Files

- src/audio/announcer.gd
- tests/integration/audio/audio_announcer_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/audio/audio_announcer_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/audio/story-002-voice-duck-and-moment-ducks.md`
- Unlocks: None
