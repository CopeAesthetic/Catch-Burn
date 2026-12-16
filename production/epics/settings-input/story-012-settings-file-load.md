# Story 012: Settings file load: clamp, keep unknown keys, unreadable fallback

> **Epic**: Settings & Input
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rules 15–16; Edge Cases: The settings file)
**Requirement**: `TR-settings-input-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File (with ADR-0004 for `DataReader` and the `CLAMP` policy)
**ADR Decision Summary**: `user://settings.json` is read with ADR-0004's `DataReader` at Settings & Input's setup, under rule 16's policy: a missing file gives the defaults; a value out of range is clamped (a `KnobSchema` with the `CLAMP` policy); an unknown action is ignored; a file that does not parse, or whose `"format"` is unknown, gives the defaults with the notice — never a refusal to start. `DataReader.exists` tells a missing file from a broken one. If `settings.json` is missing and `settings.json.tmp` exists, the tmp is read.
**ADR Version**: 2026-12-14 (ADR-0005); 2026-12-14 (ADR-0004)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; `FileAccess` return types changed in 4.4 (`breaking-changes.md`)
**Engine Notes**: Every JSON number parses as `float`; check integral fields before conversion. Unit tests must not touch the real `user://`: pass a temp path (`setup(..., settings_path)`), or inject the reader.

**Control Manifest Rules (this layer)**:
- Required: The settings file `user://settings.json` is read through `DataReader` with the `CLAMP` policy and repaired on load; never refuse to start.
- Forbidden: Never use `CLAMP` under `res://data/`. Never use `JSON.parse_string` for data.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md`, scoped to this story:*

- [ ] **AC-26:** a file with mouse sensitivity 9.0, stick deadzone 0.10 and a binding for an action named `jump` loads as sensitivity 3.0 and deadzone 0.10, and `jump` is ignored without error.
- [ ] **AC-27:** an unreadable file gives every setting its default, and the old file is kept as a backup beside it.
- [ ] **AC-49:** a file holding a key `future_option` this version does not know loads, and after Settings closes the rewritten file still holds `future_option` with its value unchanged.
- [ ] With `settings.json` missing and `settings.json.tmp` present, the tmp is read; with both missing, the defaults are used with no notice.

---

## Implementation Notes

*Derived from ADR-0005 Decision 9:*

- The file carries `"format"`. An unknown format gives the defaults with the "Some controls were reset"-style notice (ADR-0004's refusal of unknown formats does not apply here).
- Keep unknown keys in memory as an opaque `Dictionary` and write them back unchanged (story 014).
- Binding checks against rules 10, 12 and 13 are story 013.
- The backup's name is not fixed by the GDD or ADR; this story proposes `settings.json.bak` (overwritten by the next unreadable load) and records it in the doc comment.

---

## Out of Scope

- Story 013: binding repair
- Story 014: writing the file

---

## Files

- src/settings_input/settings_file.gd
- tests/unit/settings_input/settings_input_file_load_test.gd
- tests/fixtures/settings_input/ (settings-file fixtures)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/settings_input/settings_input_file_load_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-011-setting-values.md`; `production/epics/fish-database-spawn-tables/story-001-data-reader-and-report.md`, `story-002-knob-schema.md`
- Unlocks: `production/epics/settings-input/story-013-binding-repair-on-load.md`, `story-014-settings-file-write.md`
