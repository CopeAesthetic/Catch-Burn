# Story 003: new_game, snapshot shape and slot binding

> **Epic**: Save/Load (Repack)
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/save-load.md` (rules 8, 9 and 13)
**Requirement**: `TR-save-load-001`, `TR-save-load-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership
**ADR Decision Summary**: The snapshot is `{"format": 1, "world": {<section>: {"v", "data"}}, "players": {<record_key>: {"host", "steam_id" (guests), "left_day", "last_seen_s", "sections": {...}}}}`. The record fields are the registry's, not a section's. `bind_player(slot, record_key)` maps a run-time slot to a record; `snapshot` writes a present player's sections from their slot and keeps every absent record exactly as restored. `new_game()` binds slot 0 to the host record (`"host"`, `host` true), then calls each world section's `new_game()` and each player section's `new_game(0)` in registration order.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW
**Engine Notes**: None beyond story 002.

**Control Manifest Rules (this layer)**:
- Required: Every round-trip test passes the snapshot through `JSON.stringify` (full precision) and `JSON.new().parse()` before `restore`.
- Forbidden: Nothing but `SaveRegistry` writes `host`, `steam_id`, `left_day` and `last_seen_s`. Never save position, held actions, open menus or catches in progress.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0008 Decisions 4, 5 and 7 and GDD AC-10, scoped to this story:*

- [ ] `new_game()` binds slot 0 to `"host"` and calls every fake section's `new_game` once, in registration order.
- [ ] **AC-10 (registry part):** with a fake world section, a fake player section, a host and two synthetic guests bound to slots 1 and 2, the snapshot holds the world section once, the host record flagged `host` true, and each of the three records with its own copy of the player section and its own values; guests carry `steam_id` as a decimal string.
- [ ] Snapshot → `JSON.stringify` (full precision) → `JSON.new().parse()` → `restore` → snapshot gives an equal canonical form.

---

## Implementation Notes

- The GDD's header (format version, game version, slot summary) is the envelope's (ADR-0012, story 012); here only `format`.
- `record_key(slot)` reads the map back. Guest joins and leaves are ADR-0015's; tests bind synthetic guests directly.
- `restore` in this story only needs the plain path (no upgrades); story 004 adds the rest.

---

## Out of Scope

- Story 004: upgrades and refusals
- Story 005: catch-up
- ADR-0015 (Alpha): real joins and leaves

---

## Files

- src/save/save_registry.gd
- tests/unit/save_registry/save_registry_snapshot_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/save_registry/save_registry_snapshot_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/save-load/story-002-plain-values-and-canonical-form.md`
- Unlocks: `story-004-restore-upgrades-and-refusals.md`, `story-005-catch-up-for-frozen-guests.md` (in `production/epics/save-load/`)
