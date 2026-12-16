# Story 014: Guest record cap and eviction

> **Epic**: Save/Load (Repack)
> **Status**: Ready — unblocked 2026-12-16: ADR-0012, ADR-0015 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/save-load.md` (Formula 1, rule 18)
**Requirement**: `TR-save-load-006` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0015 and ADR-0012 (Accepted 2026-12-16), with ADR-0008 for the record map
**ADR Decision Summary**: ADR-0008: guest records are keyed by Steam ID (decimal string); `last_seen_s` is a registry record field; eviction (Formula 1) and the overnight joiner (rule 18) are built with ADR-0015 on `bind_player`'s map.
**ADR Version**: 2026-12-16 (ADR-0008); ADR-0012, 2026-12-16 (ADR-0015)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW
**Engine Notes**: Steam IDs are 64-bit, so they are compared as decimal strings or parsed with care (never as JSON numbers).

**Control Manifest Rules (this layer)**:
- Required: A 64-bit value is a decimal `String` in a save.
- Forbidden: Nothing but `SaveRegistry` writes `last_seen_s`.
- Guardrail: `guest_record_cap` 3–64, default 24.

---

## Acceptance Criteria

*From GDD `design/gdd/save-load.md`, scoped to this story:*

- [ ] **AC-23:** with `guest_record_cap` 24 and 24 guest records (two present), a new guest's join removes the absent guest with the lowest `last_seen_s` and the count stays 24; a tie removes the lower Steam ID; 23 records remove nothing; 20 records with the cap lowered to 10 remove the 11 least recently seen absent records with one warning; a config of 2 or 65 is refused, naming the key, and 24 is used; the host's record is never removed.

---

## Implementation Notes

- The tie-break compares Steam IDs numerically; compare the decimal strings by length, then lexically, to avoid 64-bit float loss.
- AC-34 (eviction timing around the overnight) goes with ADR-0015's overnight-joiner story.

---

## Out of Scope

- ADR-0015 (Alpha): joins, AC-34

---

## Files

- src/save/save_registry.gd
- tests/unit/save_registry/save_registry_guest_cap_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/save_registry/save_registry_guest_cap_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: ADR-0012, ADR-0015 (Accepted 2026-12-16); `production/epics/save-load/story-003-new-game-snapshot-and-slots.md`
- Unlocks: None
