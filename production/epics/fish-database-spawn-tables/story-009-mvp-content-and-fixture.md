# Story 009: MVP content and the full-game fixture

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (data rule 0; Open Question 2)
**Requirement**: `TR-fish-database-spawn-tables-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: The MVP ships `world.json` and one area file holding Lil' Puffin' Pond (`data/content/fish/<area_id>.json`). Migration Plan: the draft content document (`design/catch-n-burn/content-areas-fish-strains.md`) is converted to `data/content/` by a tools script in the first content story. Files are UTF-8 without a BOM; the tools script rejects duplicate keys.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version)
**Engine Notes**: The parser's handling of duplicate JSON keys is NOT SOURCEABLE locally, so the converter rejects them.

**Control Manifest Rules (this layer)**:
- Required: All content is JSON under `res://data/`; ordered content is a JSON array.
- Forbidden: Never write a fish, weight or rarity in code.
- Guardrail: parsing and checking all content at boot takes a few milliseconds (measured here).

---

## Acceptance Criteria

*From GDD `design/gdd/fish-database-spawn-tables.md` and ADR-0004, scoped to this story:*

- [ ] **AC-1 (shipped):** the shipped data loads to Ready and reports 1 pond and 10 entries (3 Common, 2 Uncommon, 2 Rare, 1 Epic, 1 Legendary, 1 Lost Legend), with Lil' Puffin' Pond's Commons in data order Pumpkinseed, Yellow Perch, Brown Bullhead and their weight ranges and tags from the content file.
- [ ] **AC-1 (full game):** the full-game fixture, converted from the draft content document by the tools script, loads to Ready with 32 ponds in 8 areas of 4 and 320 entries.
- [ ] The converter rejects a duplicate key and writes UTF-8 with no BOM; the load time of the full-game fixture on the M1 Mac is recorded.

---

## Implementation Notes

- Only Lil' Puffin' Pond has weight ranges and tags (Open Question 2); the full-game fixture fills the other 310 entries' missing ranges and tags with marked test values so it passes the checks, and lives under `tests/fixtures/data/`, never `data/`.
- No regional junk is written yet (Open Question 3): ship the shared list only.
- Pick a tools language the project already uses; if none, a GDScript `EditorScript` or a headless `-s` script keeps it inside Godot.

---

## Out of Scope

- Content beyond Lil' Puffin' Pond (per area, by the owner and writer)

---

## Files

- data/content/world.json
- data/content/fish/north_east.json
- tools/content/convert_fish_content.gd
- tests/fixtures/data/fish_db/full_game/
- tests/unit/fish_db/fish_db_shipped_data_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fish_db/fish_db_shipped_data_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-008-records-states-and-refusals.md`
- Unlocks: `story-004-data-access-scan-and-export.md`, `story-010-catch-request-and-roll-budget.md` (in `production/epics/fish-database-spawn-tables/`)
