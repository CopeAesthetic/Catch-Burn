# Story 003: Cue table, event dispatch and variant picks

> **Epic**: Audio
> **Status**: Ready — unblocked 2026-12-16: ADR-0014 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/audio.md` (rules 4, 5, 21)
**Requirement**: `TR-audio-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0014: Audio Buses and Cue Routing (Accepted; with ADR-0003 and ADR-0002, Accepted)
**ADR Decision Summary**: Every sound goes through one data-driven cue table into a fixed pool of pre-built players; variants and spot gaps come from `Session.rng(&"audio")` (ADR-0002). Cues are built from event hub events (ADR-0003); other systems never play sound.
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

- [ ] **AC-6:** an event with no cue plays no sound and raises no runtime error; the load check lists the event.
- [ ] **AC-7:** a cue with three variants and a fixed seed played 100 times never repeats a variant back to back and uses all three.
- [ ] **AC-32:** a cue table with a missing file, a cue on an unknown bus and an event named in another GDD's Visual/Audio table with no cue is listed in full by the load check; at runtime those events fire with nothing played and no crash.
- [ ] **AC-38:** an event with a cue starts the cue's player on the frame the event is emitted (output latency not measured).

---

## Implementation Notes

*Derived from GDD rules 4, 5 and 21:*

- The cue table is data (ADR-0004), not code; the load check also feeds story 004's pool limits.
- Dispatch subscribes through the event hub; never poll other systems.

---

## Out of Scope

- Story 004: the voice pool and gaps
- Story 001: the bus layout the cues name

---

## Files

- src/audio/cue_table.gd
- data/audio/cues.json
- tests/unit/audio/audio_cue_dispatch_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/audio/audio_cue_dispatch_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/audio/story-001-bus-tree-and-ducks.md`
- Unlocks: `production/epics/audio/story-004-voice-pool-and-priority.md`, `story-005-spot-sounds.md`
