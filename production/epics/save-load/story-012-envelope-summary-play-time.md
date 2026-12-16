# Story 012: Envelope, slot summary and play time

> **Epic**: Save/Load (Repack)
> **Status**: Blocked — BLOCKED: ADR-0012 (save file format, atomic write and threading) is not written; the envelope and header are its decision. Run `/architecture-decision` for ADR-0012, accept it, then add it to this story's ADR fields.
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/save-load.md` (rules 2, 3 and 8; Formula 2)
**Requirement**: `TR-save-load-002`, `TR-save-load-007` (provisional IDs)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0012 (not written), wrapping ADR-0008's snapshot
**ADR Decision Summary**: ADR-0008: `format` is the registry's own version; ADR-0012 wraps the snapshot dictionary in the envelope (header, checksum). The header holds the format version, game version and slot summary, and no host ID.
**ADR Version**: 2026-12-16 (ADR-0008); ADR-0012 unversioned (not written)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW
**Engine Notes**: None until ADR-0012.

**Control Manifest Rules (this layer)**:
- Required: Game-time timers use `Session.game_dt`; play time counts running time.
- Forbidden: Never write a gameplay value in code.
- Guardrail: none until ADR-0012.

---

## Acceptance Criteria

*From GDD `design/gdd/save-load.md`, scoped to this story:*

- [ ] **AC-10 (header):** the saved header holds the format version, game version and slot summary (day, area and pond, play time, last-saved date) and no host ID.
- [ ] **AC-24:** frames of 0.016 s for 60 s grow `play_time_s` by 60 (± 0.05); one frame of 3,600 s grows it by 1.0; `game_time_paused` true for 600 s doesn't grow it; a 0 s frame doesn't change it.
- [ ] **AC-2:** New Sesh over slot 2 (Day 5) with an exit during the intro leaves slot 2 byte for byte; after the intro, slot 2 holds Day 1 with no backup, so damaging it makes the slot Damaged rather than loading Day 5.

---

## Implementation Notes

- Play time is Formula 2 (1 s per-frame cap, not while paused). Where `play_time_s` lives (a registry record field or a section) is ADR-0012's call.

---

## Out of Scope

- Main Menu & Intro epic: drawing the summary (AC-3)

---

## Files

- src/save/save_load.gd
- tests/unit/save_load/save_load_envelope_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/save_load/save_load_envelope_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: ADR-0012 (not written); `production/epics/save-load/story-008-slots-and-profile-folder.md`
- Unlocks: None
