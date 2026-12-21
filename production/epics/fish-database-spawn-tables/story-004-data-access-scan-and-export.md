# Story 004: Data access scan and the export filter

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (data rule 5)
**Requirement**: `TR-fish-database-spawn-tables-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Every macOS and Windows export preset includes `data/*.json` and `data/**/*.json` in its non-resource include filter and excludes `tests/*`. The first export story checks that a release build reaches Ready. A scan finds no `FileAccess.open` or `JSON` outside `DataReader`, Save/Load and Settings & Input's settings-file writer, and no read of `res://data/` after step 3.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version)
**Engine Notes**: ADR-0004 Verification items to prove here: (3) `res://data/**` is in an exported pack and `tests/**` is not (Godot 4 may import `.json` as a JSON resource, so whether the filter is needed depends on the export mode); (4) `FileAccess.get_file_as_string` reads a `res://` file inside an exported pack. Needs export templates installed for 4.7.2.

**Control Manifest Rules (this layer)**:
- Required: Data is read only through `DataReader`, only at build step 3.
- Forbidden: Never open a file under `res://data/` outside `DataReader`; never read one after boot.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0004 Decision 7, Verification items 3–4 and Validation Criteria, scoped to this story:*

- [ ] A scan of `src/` fails, naming file and line, on `FileAccess.open`, `JSON.new`, `JSON.parse_string` or a `res://data/` path outside `DataReader`, Save/Load and the settings-file writer; a planted fixture fails it and the clean tree passes.
- [ ] The macOS and Windows export presets include `data/*.json` and `data/**/*.json` and exclude `tests/*`; a macOS release build reaches Ready with the shipped data, and its pack contains no file under `tests/` (Verification items 3–4, recorded).
- [ ] The Windows release build check is recorded when the Windows PC is available (owed; see `production/session-state/active.md`).

---

## Implementation Notes

- The ADR-0001 Windows checks are already owed on the Windows PC; batch this one with them.
- The scan follows the source-scan pattern of Event Hub story 005.

---

## Out of Scope

- Release pipeline and signing (Mac signing/notarization decision is owed separately)

---

## Files

- export_presets.cfg
- tests/unit/content/content_data_access_scan_test.gd
- production/qa/evidence/content-export-check.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/unit/content/content_data_access_scan_test.gd` plus the recorded export check in `production/qa/evidence/content-export-check.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-003-main-data-pass.md`, `story-009-mvp-content-and-fixture.md`
- Unlocks: None
