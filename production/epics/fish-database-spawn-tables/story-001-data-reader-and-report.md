# Story 001: DataReader and DataReport

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (data rules 4 and 5)
**Requirement**: `TR-fish-database-spawn-tables-001` (this story also builds ADR-0004's shared reader, used by every data file and the settings file)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: A shared `DataReader` reads a file with `FileAccess.get_file_as_string`, parses it with a `JSON` instance (not `JSON.parse_string`, which loses the error line), and collects errors into a `DataReport` instead of stopping at the first. Each error names the file, the path inside it (`ponds[0].entries[4].weight_max`) and the rule. Every file has a top-level object with `"format": <int>`; a loader refuses a version it doesn't know. `DataReader.exists` tells a missing file from a broken one.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version; no engine-reference file covers `JSON` or `FileAccess` reading)
**Engine Notes**: ADR-0004 Verification items to prove here: (1) `JSON.new().parse(text)` returns an `Error` with `get_error_line()`/`get_error_message()`; every number parses as `float`; a non-object top level is caught by `typeof`; `get_file_as_string` returns `""` on failure, reported with `FileAccess.get_open_error()`. (2) A JSON array keeps its element order (object order is not relied on).

**Control Manifest Rules (this layer)**:
- Required: All content, tuning and the action table is JSON under `res://data/`, read only through `DataReader`, only at build step 3.
- Forbidden: Never open a file under `res://data/` outside `DataReader`. Never use `JSON.parse_string` for data.
- Guardrail: parse and check all content in a few milliseconds at boot (measured in story 009).

---

## Acceptance Criteria

*From ADR-0004 Decision 2–3 and Verification items 1–2, scoped to this story:*

- [ ] `DataReader.read` on a valid fixture returns its object; on a missing file, a file with a syntax error, and a file whose top level is an array, it returns `{}` and the report holds one error naming the file and, for the syntax error, the line.
- [ ] A file with no `format`, or a `format` the caller doesn't know, is reported with the file named; `DataReport.ok()` is false after any `add` and `lines()` lists every error in order.
- [ ] A fixture array `[3, 1, 2]` parses in that order and `1` arrives as a `float` (Verification items 1–2, recorded in the test).

---

## Implementation Notes

- `DataReader` and `DataReport` are `RefCounted`; `read` is static and never throws.
- The settings file (`user://settings.json`) uses the same reader at Settings & Input's setup (ADR-0005 point 9); nothing here is specific to `res://`.
- Fixtures go under `tests/fixtures/data/`.

---

## Out of Scope

- Story 002: knob schemas
- Story 005 onward: Fish DB's own checks

---

## Files

- src/content/data_reader.gd
- src/content/data_report.gd
- tests/unit/content/content_data_reader_test.gd
- tests/fixtures/data/reader/

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/content/content_data_reader_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None (test setup from `/test-setup`)
- Unlocks: `story-002-knob-schema.md`, `story-005-pond-structure-checks.md` (in `production/epics/fish-database-spawn-tables/`); `production/epics/settings-input/story-001-action-table-and-inputmap.md`, `story-012-settings-file-load.md`
