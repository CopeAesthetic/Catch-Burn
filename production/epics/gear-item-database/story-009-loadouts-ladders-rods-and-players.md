# Story 009: Loadouts: ladders, rod trade-offs and per-player resolves

> **Epic**: Gear & Item Database
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/gear-item-database.md` (Core Rules "How a gameplay system gets a value"; Formula 3)
**Requirement**: `TR-gear-item-database-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: The caller fetches the loadout from Inventory and passes it with its own base to `resolve`; Gear keeps nothing between calls, so each player's resolve is independent. Only the best owned step of a ladder counts.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Players are `int` slots; per-player state is the caller's. `resolve` is injected, not a singleton.
- Forbidden: Never store a loadout in the database.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/gear-item-database.md`, scoped to this story:*

- [ ] **AC-17:** a loadout owning the Lunchbox and the Marine Cooler resolves `stash_slots` to 9, and still 9 after the Hard-Side Cooler is also owned.
- [ ] **AC-21 and AC-22:** with the same base, `needle_speed` for a Baitcaster loadout is 10% higher and for Grandpa's Cane Pole equals the base; a loadout with the Graphite Pro Rod resolves `green_zone` to 1.2 × base.
- [ ] **AC-33:** with player A holding the Baitcaster and player B the Cane Pole, A's `needle_speed` is 10% higher and B's equals the base; when A also equips a −15% `bite_wait` lure, B's `bite_wait` is unchanged.

---

## Implementation Notes

- `loadout` is the shape Inventory & Storage supplies; its open half is TR-inventory-storage-004. Use a minimal test loadout (equipped slot ids plus owned ladder step ids) behind one constructor so the shape can change in one place.
- AC-22's "equipped through the debug toggle" is Inventory's path to the loadout; this story proves the resolved value from a test loadout holding the Graphite Pro Rod.
- Rod and lure data for these tests are fixtures, not shipped data (Open Question 2).

---

## Out of Scope

- Inventory & Storage epic: the debug toggle, equip refusals (AC-18)
- Story 010: retired items

---

## Files

- src/gear_db/gear_db.gd
- tests/unit/gear_db/gear_db_resolve_loadout_test.gd
- tests/fixtures/data/gear_db/

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/gear_db/gear_db_resolve_loadout_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/gear-item-database/story-007-flats-flat-max-and-zero-floor.md`, `story-008-factors-smoking-items-and-mask.md`
- Unlocks: `story-012-gear-never-opens-a-rarity.md`
