# Story 003: Main data pass at step 3 and the data error screen

> **Epic**: Fish Database & Spawn Tables
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fish-database-spawn-tables.md` (data rule 4: the game does not start with bad data)
**Requirement**: `TR-fish-database-spawn-tables-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format (with ADR-0002 for the build)
**ADR Decision Summary**: Everything under `res://data/` loads at build step 3: Fish DB, then Gear DB, then the strain catalogue, then every tuning file and the action table. Content databases are pure `RefCounted` objects held by `Main` and injected, never added to the tree. If any database or tuning file fails, `Main.build()` stops after step 3 and returns the `DataReport`. The real start prints every error with `printerr` and shows them on a standalone error screen (a plain `Control` on the default theme); only when headless does it call `get_tree().quit(1)`. Tests call `Main.build()` and inspect the report.
**ADR Version**: 2026-12-14 (ADR-0004, ADR-0002)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (engine version)
**Engine Notes**: When `quit` takes effect is NOT SOURCEABLE locally; the real start returns right after calling it.

**Control Manifest Rules (this layer)**:
- Required: Build order step 3 is FishDB/GearDB/strains/tuning/action table. Data is read only through `DataReader`, only at step 3.
- Forbidden: Never clamp, default or repair bad content (except declared `FALLBACK` knobs).
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0004 Decision 3–4 and Validation Criteria, scoped to this story:*

- [ ] `Main.build()` with clean data runs step 3 (Fish DB, then each registered system's `knob_schema()` against its tuning file), holds the databases and validated knobs, and passes each later module its own knobs in `setup()`.
- [ ] `Main.build()` with one broken fixture stops after step 3 and returns a report naming it; no module past step 3 exists.
- [ ] The real start with a broken data folder prints every error and shows them on the error screen (screenshot retained); a headless smoke run of the real start with a broken data folder exits with code 1.

---

## Implementation Notes

- Gear DB and the strain catalogue join step 3 in their own epics; this story builds the pass so they slot in (Gear loads only after Fish DB is Ready).
- The tuning-file list comes from the systems' classes, so `Main` can check knobs before the systems exist (ADR-0004 point 5).
- Inject the data root path so tests point `Main.build()` at `tests/fixtures/data/`.

---

## Out of Scope

- Gear & Item Database and Strains & Unlock Chain epics: their loads at step 3
- Session & Composition story 005: the rest of the build

---

## Files

- src/main/main.gd
- src/main/data_error_screen.gd
- tests/integration/content/content_main_data_pass_test.gd
- production/qa/evidence/data-error-screen.png

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/content/content_main_data_pass_test.gd` OR playtest doc; the error-screen screenshot retained

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fish-database-spawn-tables/story-002-knob-schema.md`, `story-008-records-states-and-refusals.md`; `production/epics/session-composition/story-005-main-composition-root.md`
- Unlocks: `production/epics/fish-database-spawn-tables/story-004-data-access-scan-and-export.md`
